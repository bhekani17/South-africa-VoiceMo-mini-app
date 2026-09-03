import { GoogleGenAI } from '@google/genai';

async function test() {
  const ai = new GoogleGenAI({ apiKey: 'AQ.Ab8RN6IwxEQyeWD0x0TID8g7GtM1oNTh7d1DQlUcTnw-WqOAiQ' });
  try {
    const response = await ai.models.generateContent({
      model: 'gemini-3.6-flash',
      contents: [{role: 'user', parts: [{text: 'Hello, testing JSON return!'}]}],
      config: { 
        systemInstruction: 'Return JSON: { "status": "ok" }',
        responseMimeType: 'application/json' 
      },
    });
    console.log("Success! Response is:", response.text);
  } catch (e) {
    console.error("Error:", e.message);
  }
}
test();
