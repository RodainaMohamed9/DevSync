const functions = require("firebase-functions");
const axios = require("axios");

// We use axios to call the Gemini API, add it to package.json later
exports.getRecommendations = functions.https.onCall(async (data, context) => {
  // 1. Ensure the user is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError(
        "unauthenticated", "You must be logged in.");
  }

  const { developerProfile, candidateProjects } = data;

  // 2. Your Gemini API Key (We will set it as an environment variable)
  const GEMINI_API_KEY = functions.config().gemini.key;

  if (!GEMINI_API_KEY) {
    throw new functions.https.HttpsError(
        "failed-precondition", "Gemini API key not configured.");
  }

  // 3. The Prompt
  const prompt = `
    You are a matching assistant for open-source collaboration.
    Developer Profile: ${JSON.stringify(developerProfile)}
    Candidate Projects: ${JSON.stringify(candidateProjects)}
    
    Task: Rank the top 3 projects that fit this developer.
    Return ONLY valid JSON in this format:
    [{"projectId": "...", "score": 0-100, "reason": "..."}]
    Do not include markdown or any other text.
  `;

  // 4. Call Gemini API
  try {
    const response = await axios.post(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${GEMINI_API_KEY}`,
        {
          contents: [{ parts: [{ text: prompt }] }],
        },
        {
          headers: { "Content-Type": "application/json" },
        },
    );

    // 5. Extract the text response from Gemini
    const aiTextResponse = response.data.candidates[0].content.parts[0].text;

    // 6. Return the parsed JSON to Flutter
    return { recommendations: aiTextResponse };
  } catch (error) {
    console.error("Gemini API Error:", error.response ? error.response.data : error.message);
    throw new functions.https.HttpsError(
        "internal", "Failed to get recommendations from AI.");
  }
});