import { W as WebPlugin } from "./index-x1-DV2RW.js";
class AppTrackingTransparencyWeb extends WebPlugin {
  getStatus() {
    return Promise.resolve({ status: "authorized" });
  }
  requestPermission() {
    return Promise.resolve({ status: "authorized" });
  }
}
export {
  AppTrackingTransparencyWeb
};
