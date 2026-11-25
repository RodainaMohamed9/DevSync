const axios = require("axios");

const CACHE_TTL = 15 * 60 * 1000;
const MAX_CACHE_ENTRIES = 100;
const MAX_SEARCHES_PER_MINUTE = 8;

const cache = new Map();
const pending = new Map();
const searchTimes = [];

const languageAliases = {
  flutter: "Dart",
  dart: "Dart",
  react: "JavaScript",
  "react native": "JavaScript",
  node: "JavaScript",
  "node.js": "JavaScript",
  javascript: "JavaScript",
  typescript: "TypeScript",
  python: "Python",
  django: "Python",
  flask: "Python",
  java: "Java",
  kotlin: "Kotlin",
  swift: "Swift",
  "c++": "C++",
  "c#": "C#",
  ".net": "C#",
  php: "PHP",
  laravel: "PHP",
  go: "Go",
  golang: "Go",
  rust: "Rust",
  ruby: "Ruby",
  html: "HTML",
  css: "CSS",
};

class GithubServiceError extends Error {
  constructor(message, status = 503) {
    super(message);
    this.status = status;
  }
}

function getHeaders() {
  const headers = {
    Accept: "application/vnd.github+json",
    "User-Agent": "DevSync-Backend",
    "X-GitHub-Api-Version": "2022-11-28",
  };

  if (process.env.GITHUB_TOKEN) {
    headers.Authorization =
      `Bearer ${process.env.GITHUB_TOKEN}`;
  }

  return headers;
}

function normalizeSkills(skills) {
  if (!Array.isArray(skills)) {
    return [];
  }

  return [...new Set(
    skills
      .filter((skill) => typeof skill === "string")
      .map((skill) => skill.trim().toLowerCase())
      .filter((skill) => skill && skill.length <= 50)
  )].slice(0, 20);
}

function buildQuery(skills) {
  const normalized = normalizeSkills(skills);

  const base = [
    "is:public",
    "archived:false",
    "fork:false",
    "good-first-issues:>0",
  ];

  if (normalized.includes("flutter")) {
    base.push("language:Dart", "topic:flutter");
  } else {
    const language = normalized
      .map((skill) => Object.hasOwn(languageAliases, skill) ? languageAliases[skill] : undefined)
      .find(Boolean);

    if (language) {
      base.push(`language:"${language}"`);
    }
  }

  return base.join(" ");
}

function normalizeRepository(repo) {
  const skills = new Set();

  if (repo.language) {
    skills.add(repo.language);
  }

  if (Array.isArray(repo.topics)) {
    for (const topic of repo.topics.slice(0, 10)) {
      skills.add(topic);
    }
  }

  return {
    projectId: `github_${repo.id}`,

    source: "github",
    external: true,
    canSendRequest: false,

    ownerId: null,
    ownerName: repo.owner?.login || "",
    ownerAvatarUrl: repo.owner?.avatar_url || "",

    title: repo.name,
    fullName: repo.full_name,
    description: repo.description || "",

    requiredSkills: [...skills],
    difficulty: "Unknown",
    contributionType: "General",

    repositoryUrl: repo.html_url,
    issuesUrl: `${repo.html_url}/issues`,

    status: "open",

    language: repo.language || "",
    stars: repo.stargazers_count || 0,
    forks: repo.forks_count || 0,
    openIssues: repo.open_issues_count || 0,

    license: repo.license?.spdx_id || null,

    createdAt: repo.created_at || null,
    updatedAt: repo.updated_at || null,
  };
}

function readCache(key) {
  const entry = cache.get(key);

  if (!entry) return null;

  if (Date.now() - entry.timestamp > CACHE_TTL) {
    cache.delete(key);
    return null;
  }

  return entry.projects;
}

function writeCache(key, projects) {
  if (cache.size >= MAX_CACHE_ENTRIES) {
    const oldestKey = cache.keys().next().value;
    cache.delete(oldestKey);
  }

  cache.set(key, {
    timestamp: Date.now(),
    projects,
  });
}

function checkRateLimit() {
  const now = Date.now();

  while (
    searchTimes.length &&
    now - searchTimes[0] >= 60000
  ) {
    searchTimes.shift();
  }

  if (
    searchTimes.length >= MAX_SEARCHES_PER_MINUTE
  ) {
    throw new GithubServiceError(
      "GitHub search limit reached. Please try again shortly.",
      429
    );
  }

  searchTimes.push(now);
}

async function fetchRepositories(query, limit) {
  checkRateLimit();

  try {
    const response = await axios.get(
      "https://api.github.com/search/repositories",
      {
        headers: getHeaders(),

        params: {
          q: query,
          sort: "updated",
          order: "desc",
          per_page: limit,
        },

        timeout: 12000,
        maxRedirects: 0,
      }
    );

    const repositories = response.data?.items;

    if (!Array.isArray(repositories)) {
      throw new GithubServiceError(
        "Invalid GitHub response."
      );
    }

    const unique = new Map();

    for (const repo of repositories) {
      if (
        repo.private ||
        repo.archived ||
        repo.disabled ||
        repo.fork ||
        !repo.id ||
        !repo.html_url
      ) {
        continue;
      }

      const project = normalizeRepository(repo);

      unique.set(project.projectId, project);
    }

    return [...unique.values()];
  } catch (error) {
    if (error instanceof GithubServiceError) {
      throw error;
    }

    const status = error.response?.status;

    if (
      status === 429 ||
      (
        status === 403 &&
        (
          error.response?.headers?.["x-ratelimit-remaining"] === "0" ||
          error.response?.headers?.["retry-after"] ||
          /rate limit/i.test(
            error.response?.data?.message || ""
          )
        )
      )
    ) {
      throw new GithubServiceError(
        "GitHub API limit reached. Please try again later.",
        429
      );
    }

    throw new GithubServiceError(
      "GitHub projects are temporarily unavailable."
    );
  }
}

async function discoverProjects({
  skills = [],
  limit = 20,
} = {}) {
  const safeLimit = Number.isInteger(limit)
    ? Math.max(1, Math.min(limit, 30))
    : 20;

  const query = buildQuery(skills);

  const cacheKey = `${query}:${safeLimit}`;

  const cached = readCache(cacheKey);

  if (cached !== null) {
    return {
      projects: cached,
      cached: true,
    };
  }

  if (pending.has(cacheKey)) {
    const projects = await pending.get(cacheKey);

    return {
      projects,
      cached: false,
    };
  }

  const request = fetchRepositories(
    query,
    safeLimit
  );

  pending.set(cacheKey, request);

  try {
    const projects = await request;

    writeCache(cacheKey, projects);

    return {
      projects,
      cached: false,
    };
  } finally {
    pending.delete(cacheKey);
  }
}

module.exports = {
  discoverProjects,
  GithubServiceError,
};
