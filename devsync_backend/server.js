require('dotenv').config();
const express = require('express');
const cors = require('cors');
const axios = require('axios');

const app = express();
app.use(cors());
app.use(express.json());

app.post('/api/recommend', async (req, res) => {
  try {
    const { developerProfile, candidateProjects } = req.body;
    const apiKey = process.env.GEMINI_API_KEY;

    if (!apiKey) {
      console.log("ERROR: API key is missing in .env file");
      return res.status(500).json({ error: 'API key not configured on server' });
    }

    const prompt = `
      You are a matching assistant for open-source collaboration.
      Developer Profile: ${JSON.stringify(developerProfile)}
      Candidate Projects: ${JSON.stringify(candidateProjects)}
      
      Task: Rank the top 3 projects that fit this developer.
      Return ONLY valid JSON in this format:
      [{"projectId": "...", "score": 0-100, "reason": "..."}]
      Do not include markdown or any other text.
    `;

    // Using gemini-3.8-flash as recommended by the API error message
     const response = await axios.post(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-lite-latest:generateContent?key=${apiKey}`,
      { contents: [{ parts: [{ text: prompt }] }] },
      { headers: { 'Content-Type': 'application/json' } }
    );

    const aiTextResponse = response.data.candidates[0].content.parts[0].text;
    res.json({ recommendations: aiTextResponse });

  } catch (error) {
    if (error.response) {
      console.error("Google API Error Details:", error.response.data);
    } else {
      console.error("Network Error:", error.message);
    }
    res.status(500).json({ error: 'Failed to get recommendations' });
  }
});

const PORT = 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});
const nodemailer = require('nodemailer');

const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: 'rodainamohammed911@gmail.com', // Your Gmail address
    pass: 'pjeiuqczlemjsrnh', // Use an app password for Gmail  
  },
   tls: {
    rejectUnauthorized: false
  }
});

let otpStore = {};

app.post('/api/send-otp', async (req, res) => {
  const { email } = req.body;
  if (!email) return res.status(400).json({ error: 'Email is required' });

  // Generate 6-digit code
  const otp = Math.floor(100000 + Math.random() * 900000).toString();
  otpStore[email] = otp; // Save code

  const mailOptions = {
    from: 'DevSync <your_email@gmail.com>',
    to: email,
    subject: 'Your DevSync Verification Code',
    text: `Your verification code is: ${otp}\n\nThis code will expire in 10 minutes.`,
  };

  try {
    await transporter.sendMail(mailOptions);
    res.json({ success: true, message: 'OTP sent successfully' });
  } catch (error) {
    console.error('Email error:', error);
    res.status(500).json({ error: 'Failed to send email' });
  }
});

app.post('/api/verify-otp', (req, res) => {
  const { email, otp } = req.body;
  if (otpStore[email] === otp) {
    delete otpStore[email]; // Clear after use
    res.json({ success: true, message: 'OTP verified' });
  } else {
    res.status(400).json({ error: 'Invalid or expired OTP' });
  }
});