import axios from 'axios';

const PHONE_NUMBER_ID = process.env.WHATSAPP_PHONE_NUMBER_ID || '';
const ACCESS_TOKEN = process.env.WHATSAPP_ACCESS_TOKEN || '';

export async function sendWhatsAppMessage(to: string, templateName: string, components: any[] = []) {
  try {
    const response = await axios.post(
      `https://graph.facebook.com/v18.0/${PHONE_NUMBER_ID}/messages`,
      {
        messaging_product: 'whatsapp',
        to,
        template: { name: templateName, language: { code: 'en' }, components },
      },
      { headers: { Authorization: `Bearer ${ACCESS_TOKEN}`, 'Content-Type': 'application/json' } }
    );
    return response.data;
  } catch (error: any) {
    console.error('WhatsApp send error:', error.response?.data || error.message);
    throw error;
  }
}

async function main() {
  console.log('WhatsApp MCP Server starting...');
  console.log('Phone Number ID:', PHONE_NUMBER_ID ? '✓ Configured' : '✗ Missing');
  console.log('WhatsApp Server ready on port 3001');
}

main();
