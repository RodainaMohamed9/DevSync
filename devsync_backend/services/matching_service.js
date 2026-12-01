const aliases = {
  js: "javascript",
  ts: "typescript",
  "nodejs": "node.js",
  "reactjs": "react",
  "react.js": "react",
  cpp: "c++",
  csharp: "c#",
  golang: "go",
  "html5": "html",
  "css3": "css",
};

function normalizeSkill(value) {
  if (typeof value !== "string") {
    return "";
  }

  const skill = value.trim().toLowerCase();

  return Object.hasOwn(aliases, skill) ? aliases[skill] : skill;
}

function normalizeSkills(values) {
  if (!Array.isArray(values)) {
    return [];
  }

  return [...new Set(
    values
      .filter(
        (value) =>
          typeof value === "string" &&
          value.length <= 50
      )
      .map(normalizeSkill)
      .filter(Boolean)
  )].slice(0, 50);
}

function normalizeLevel(value) {
  if (typeof value !== "string") {
    return "Unknown";
  }

  const levels = {
    beginner: "Beginner",
    intermediate: "Intermediate",
    "mid-level": "Intermediate",
    "mid level": "Intermediate",
    midlevel: "Intermediate",
    advanced: "Advanced",
    senior: "Advanced",
  };

  const key = value.trim().toLowerCase();
  return Object.hasOwn(levels, key) ? levels[key] : "Unknown";
}

function calculateExperienceScore(
  developerLevel,
  projectDifficulty
) {
  const levels = {
    Beginner: 1,
    Intermediate: 2,
    Advanced: 3,
  };

  const developer = Object.hasOwn(levels, developerLevel) ? levels[developerLevel] : null;
  const project = Object.hasOwn(levels, projectDifficulty) ? levels[projectDifficulty] : null;

  if (!developer || !project) {
    return null;
  }

  if (developer >= project) {
    return 100;
  }

  if (project - developer === 1) {
    return 60;
  }

  return 20;
}

function calculateMatch(
  developerProfile,
  project
) {
  const developerSkills = new Set(
    normalizeSkills(developerProfile.skills)
  );

  const requiredSkills = normalizeSkills(
    project.requiredSkills
  );

  const matchedSkills = requiredSkills.filter(
    (skill) => developerSkills.has(skill)
  );

  const missingSkills = requiredSkills.filter(
    (skill) => !developerSkills.has(skill)
  );

  const skillScore = requiredSkills.length
    ? (
        matchedSkills.length /
        requiredSkills.length
      ) * 100
    : 0;

  const experienceScore =
    calculateExperienceScore(
      normalizeLevel(developerProfile.level),
      normalizeLevel(project.difficulty)
    );

  const score = Math.round(
    experienceScore === null ||
    requiredSkills.length === 0
      ? skillScore
      : skillScore * 0.85 +
        experienceScore * 0.15
  );

  const reasons = [];

  if (matchedSkills.length > 0) {
    reasons.push(
      `Matching skills: ${matchedSkills.join(", ")}.`
    );
  } else {
    reasons.push(
      "No direct skill overlap was found."
    );
  }

  if (missingSkills.length > 0) {
    reasons.push(
      `Skills to develop: ${missingSkills.join(", ")}.`
    );
  }

  if (requiredSkills.length === 0) {
    reasons.push(
      "Project skill requirements are unavailable."
    );
  }

  if (experienceScore === 100) {
    reasons.push(
      "Your experience level meets the listed difficulty."
    );
  } else if (experienceScore === null) {
    reasons.push(
      "Experience compatibility could not be assessed."
    );
  } else {
    reasons.push(
      "This project may require additional experience."
    );
  }

  return {
    projectId: project.projectId,
    score: Math.max(0, Math.min(100, score)),
    reason: reasons.join(" "),
    matchedSkills,
    missingSkills,
  };
}

function rankProjects(
  developerProfile,
  candidateProjects,
  limit = 5
) {
  return candidateProjects
    .map(
      (project) => calculateMatch(
        developerProfile,
        project
      )
    )
    .sort(
      (a, b) =>
        b.score - a.score ||
        a.projectId.localeCompare(b.projectId)
    )
    .slice(0, limit);
}

module.exports = {
  normalizeSkills,
  normalizeLevel,
  calculateMatch,
  rankProjects,
};
