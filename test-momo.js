import { getBasicUserInfo } from './backend/src/services/momoApiClient.js';
(async () => {
  try {
    const info = await getBasicUserInfo({}, '27830000000');
    console.log("INFO", info);
  } catch (e) {
    console.error("ERROR", e);
  }
})();
