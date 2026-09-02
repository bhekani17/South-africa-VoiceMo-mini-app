import { checkAccountHolderActive } from './backend/src/services/momoApiClient.js';
(async () => {
  try {
    const active = await checkAccountHolderActive({}, '+27830000000', 'disbursement');
    console.log("ACTIVE", active);
  } catch (e) {
    console.error("ERROR", e);
  }
})();
