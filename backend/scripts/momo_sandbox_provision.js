#!/usr/bin/env node

/**
 * MTN MoMo Developer Sandbox API User & Key Provisioner
 * Automatically provisions an API User UUID and generates an API Key on https://sandbox.momodeveloper.mtn.com
 */

import { generateReferenceId, createSandboxApiUser, createSandboxApiKey, getAccessToken } from '../src/services/momoApiClient.js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function loadDevVars() {
  const devVarsPath = path.resolve(__dirname, '../.dev.vars');
  const env = {
    MOMO_BASE_URL: 'https://sandbox.momodeveloper.mtn.com',
    MOMO_ENV: 'sandbox',
    MOMO_CURRENCY: 'ZAR',
  };

  if (fs.existsSync(devVarsPath)) {
    const content = fs.readFileSync(devVarsPath, 'utf8');
    content.split('\n').forEach(line => {
      const trimmed = line.trim();
      if (trimmed && !trimmed.startsWith('#') && trimmed.includes('=')) {
        const [k, ...v] = trimmed.split('=');
        env[k.trim()] = v.join('=').trim();
      }
    });
  }
  return { env, devVarsPath };
}

async function main() {
  console.log('═══════════════════════════════════════════════════════════════');
  console.log('  🌟 MTN MoMo Developer Sandbox Provisioning Tool');
  console.log('  Target: https://sandbox.momodeveloper.mtn.com');
  console.log('═══════════════════════════════════════════════════════════════\n');

  const { env, devVarsPath } = await loadDevVars();

  const subKey = process.argv[2] || env.MOMO_SUBSCRIPTION_KEY || 'dbb663a2429e4d9ca84dbbcbe2bb59e6';
  env.MOMO_SUBSCRIPTION_KEY = subKey;

  console.log(`🔑 Using Subscription Key: ${subKey}`);

  const apiUserUuid = generateReferenceId();
  console.log(`📌 Generated API User UUID: ${apiUserUuid}`);

  try {
    console.log('⏳ Step 1: Registering API User on MTN Sandbox (/v1_0/apiuser)...');
    await createSandboxApiUser(env, apiUserUuid, 'webhook.site');
    console.log('✅ API User successfully registered.');

    console.log('⏳ Step 2: Generating API Key (/v1_0/apiuser/{uuid}/apikey)...');
    const apiKey = await createSandboxApiKey(env, apiUserUuid);
    console.log(`✅ API Key successfully generated: ${apiKey}`);

    // Update env for token test
    env.MOMO_API_USER = apiUserUuid;
    env.MOMO_API_KEY = apiKey;
    env.MOMO_COLLECTION_KEY = `${apiUserUuid}:${apiKey}`;

    console.log('⏳ Step 3: Verifying OAuth2 Token creation (/collection/token/)...');
    const token = await getAccessToken(env, 'collection');
    console.log(`✅ Access Token successfully created! Length: ${token.length} chars (First 20 chars: ${token.substring(0, 20)}...)`);

    console.log('\n═══════════════════════════════════════════════════════════════');
    console.log('🎉 PROVISIONING COMPLETE!');
    console.log('═══════════════════════════════════════════════════════════════');
    console.log(`API User UUID  : ${apiUserUuid}`);
    console.log(`API Key        : ${apiKey}`);
    console.log(`Subscription Key: ${subKey}`);
    console.log(`Base URL       : ${env.MOMO_BASE_URL}`);
    console.log(`Environment    : ${env.MOMO_ENV}`);
    console.log('═══════════════════════════════════════════════════════════════\n');

    // Offer to update .dev.vars if requested
    if (process.argv.includes('--save') || process.argv.includes('-s')) {
      let content = fs.existsSync(devVarsPath) ? fs.readFileSync(devVarsPath, 'utf8') : '';
      const updates = {
        MOMO_BASE_URL: 'https://sandbox.momodeveloper.mtn.com',
        MOMO_ENV: 'sandbox',
        MOMO_CURRENCY: 'EUR',
        MOMO_SUBSCRIPTION_KEY: subKey,
        MOMO_COLLECTION_KEY: `${apiUserUuid}:${apiKey}`,
        MOMO_DISBURSEMENT_KEY: `${apiUserUuid}:${apiKey}`,
      };

      for (const [key, val] of Object.entries(updates)) {
        const regex = new RegExp(`^${key}=.*$`, 'm');
        if (regex.test(content)) {
          content = content.replace(regex, `${key}=${val}`);
        } else {
          content += `\n${key}=${val}`;
        }
      }

      fs.writeFileSync(devVarsPath, content.trim() + '\n', 'utf8');
      console.log(`💾 Successfully updated .dev.vars with new sandbox credentials!`);
    }

  } catch (err) {
    console.error('\n❌ Provisioning Failed:', err.message);
    if (err.details) {
      console.error('Details:', JSON.stringify(err.details, null, 2));
    }
  }
}

main();
