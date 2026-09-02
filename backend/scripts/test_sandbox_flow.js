#!/usr/bin/env node

/**
 * MTN MoMo Developer Sandbox Full Flow Verification
 * Tests:
 * 1. OAuth2 Bearer Token generation
 * 2. Collection Account Balance
 * 3. Collection v1.0 Request-To-Pay + Status check
 * 4. Collection v2.0 CreatePayments + Status check
 * 5. Account Holder Active check
 */

import {
  getAccessToken,
  getAccountBalance,
  requestToPay,
  checkRequestToPayStatus,
  createPaymentsV2,
  getPaymentV2Status,
  checkAccountHolderActive,
  generateReferenceId,
} from '../src/services/momoApiClient.js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function loadEnv() {
  const devVarsPath = path.resolve(__dirname, '../.dev.vars');
  const env = {
    MOMO_BASE_URL: 'https://sandbox.momodeveloper.mtn.com',
    MOMO_ENV: 'sandbox',
    MOMO_CURRENCY: 'ZAR',
    MOMO_SUBSCRIPTION_KEY: 'dbb663a2429e4d9ca84dbbcbe2bb59e6',
    MOMO_COLLECTION_KEY: 'c6aa9738-7e6b-4de5-ad8c-947fbdee032f:07069f088b8c4e48ade327c18289609a',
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
  return env;
}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function run() {
  console.log('═══════════════════════════════════════════════════════════════');
  console.log('  🧪 MTN MoMo Developer Sandbox Verification Suite');
  console.log('  Target URL: https://sandbox.momodeveloper.mtn.com');
  console.log('═══════════════════════════════════════════════════════════════\n');

  const env = await loadEnv();
  console.log(`Config: BaseUrl=${env.MOMO_BASE_URL} | Env=${env.MOMO_ENV} | Currency=${env.MOMO_CURRENCY}`);

  // Test 1: OAuth2 Access Token
  console.log('\n▶ TEST 1: Generating OAuth2 Bearer Token...');
  let token;
  try {
    token = await getAccessToken(env, 'collection');
    console.log(`  ✅ SUCCESS! Token obtained: ${token.substring(0, 25)}...`);
  } catch (err) {
    console.error(`  ❌ FAILED: ${err.message}`);
    return;
  }

  // Test 2: Account Balance
  console.log('\n▶ TEST 2: Querying Collection Account Balance (/account/balance)...');
  try {
    const balance = await getAccountBalance(env, 'collection');
    console.log(`  ✅ SUCCESS! Available Balance:`, balance);
  } catch (err) {
    console.warn(`  ⚠️ Account Balance note: ${err.message}`);
  }

  // Test 3: Collection v1.0 Request-To-Pay
  const testPhone = '27830000000';
  const v1Ref = generateReferenceId();
  console.log(`\n▶ TEST 3: Collection v1.0 RequestToPay (POST /collection/v1_0/requesttopay)...`);
  console.log(`  Reference ID: ${v1Ref}`);
  try {
    const v1Res = await requestToPay(env, testPhone, 10.0, v1Ref, 'Test MoMo v1.0 Payment');
    console.log(`  ✅ SUCCESS! Request accepted:`, v1Res);

    console.log('  ⏳ Waiting 2s before querying status...');
    await sleep(2000);

    const v1Status = await checkRequestToPayStatus(env, v1Ref);
    console.log(`  📊 v1.0 Payment Status:`, v1Status);
  } catch (err) {
    console.error(`  ❌ v1.0 FAILED: ${err.message}`);
  }

  // Test 4: Collection v2.0 CreatePayments
  const v2Ref = generateReferenceId();
  console.log(`\n▶ TEST 4: Collection v2.0 CreatePayments (POST /collection/v2_0/payment)...`);
  console.log(`  Reference ID: ${v2Ref}`);
  try {
    const v2Res = await createPaymentsV2(env, {
      amount: '25.00',
      currency: env.MOMO_CURRENCY || 'EUR',
      customerReference: testPhone,
      serviceProviderUserName: 'MOCREDIT',
      receiverMessage: 'Test MoMo v2.0 Payment',
      senderNote: 'MOCREDIT Sandbox',
      referenceId: v2Ref,
    });
    console.log(`  ✅ SUCCESS! v2.0 Payment accepted:`, v2Res);

    console.log('  ⏳ Waiting 2s before querying status...');
    await sleep(2000);

    const v2Status = await getPaymentV2Status(env, v2Ref);
    console.log(`  📊 v2.0 Payment Status:`, v2Status);
  } catch (err) {
    console.error(`  ❌ v2.0 FAILED: ${err.message}`);
  }

  // Test 5: Account Holder Active
  console.log(`\n▶ TEST 5: Checking Account Holder Active Status (/accountholder/msisdn/${testPhone}/active)...`);
  try {
    const isActive = await checkAccountHolderActive(env, testPhone, 'collection');
    console.log(`  ✅ Account Active Result: ${isActive}`);
  } catch (err) {
    console.warn(`  ⚠️ Active check note: ${err.message}`);
  }

  console.log('\n═══════════════════════════════════════════════════════════════');
  console.log('🎉 SANDBOX VERIFICATION COMPLETED!');
  console.log('═══════════════════════════════════════════════════════════════\n');
}

run();
