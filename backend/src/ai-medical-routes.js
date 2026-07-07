// backend/src/ai-medical-routes.js
require('dotenv').config();
const express = require('express');
const router = express.Router();

router.get('/health', (req, res) => {
  res.json({ status: 'ok', provider: 'ollama' });
});

router.post('/chat', async (req, res) => {
  const { query, language = 'en' } = req.body;

  if (!query || query.trim().length === 0) {
    return res.status(400).json({ error: 'Query is required' });
  }

  console.log(`🔹 Incoming: "${query}" (${language})`);

  const systemPrompt = `You are Health Saathi, a helpful medical assistant.
- Provide general educational information about first aid, symptoms, and medicines.
- NEVER give a diagnosis, treatment recommendation, or prescribe medication.
- Always include a disclaimer that this is not a substitute for professional medical care.
- If the user describes an emergency, urge them to call 108 immediately.
- Respond in the language: ${language}.
- Keep responses clear, concise, and under 200 words.`;

  try {
    const response = await fetch('http://localhost:11434/api/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        model: 'llama3.2:3b', // change to 'llama3.2' if you pulled the larger one
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: query }
        ],
        stream: false,
        options: {
          temperature: 0.7,
          num_predict: 300
        }
      })
    });

    if (!response.ok) {
      const errorText = await response.text();
      throw new Error(`Ollama error (${response.status}): ${errorText}`);
    }

    const data = await response.json();
    const answer = data.message.content;
    console.log(`✅ AI response sent (${answer.length} chars)`);
    res.json({ answer });

  } catch (error) {
    console.error('❌ Ollama error:', error.message);
    res.status(500).json({
      error: 'AI service unavailable',
      details: error.message || 'Unknown error'
    });
  }
});

router.post('/classify', async (req, res) => {
  res.json({ id: null, type: null });
});

module.exports = router;