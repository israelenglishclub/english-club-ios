import { SplashScreen } from '@capacitor/splash-screen';
import { Camera } from '@capacitor/camera';
import { Capacitor } from '@capacitor/core';
import { StatusBar } from '@capacitor/status-bar';
import { AppTrackingTransparency } from 'capacitor-plugin-app-tracking-transparency';

// iOS status bar fix
if (Capacitor.getPlatform() === 'ios') {
  StatusBar.setOverlaysWebView({ overlay: false });
}

// ATT permission
const requestTracking = async () => {
  const status = await AppTrackingTransparency.requestPermission();
  console.log('Tracking status:', status);
};

setTimeout(() => {
  requestTracking();
}, 2000);

console.log("ATT JS FILE LOADED");

// DEBUG
setTimeout(() => {
  console.log("Trying ATT now");

  if (window.Capacitor && window.Capacitor.Plugins) {
    console.log("Capacitor exists");
    console.log("Plugins:", window.Capacitor.Plugins);
  } else {
    console.log("Capacitor NOT found");
  }
}, 2000);

// --------------------------------------------
// 🚨 חשוב: אין כאן יותר Facebook events
// כל האירועים עוברים רק דרך MetaBridgeV3
// --------------------------------------------

window.customElements.define(
  'capacitor-welcome',
  class extends HTMLElement {
    constructor() {
      super();

      SplashScreen.hide();

      const root = this.attachShadow({ mode: 'open' });

      root.innerHTML = `
    <style>
      :host {
        font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        display: block;
        width: 100%;
        height: 100%;
      }
      .button {
        display: inline-block;
        padding: 10px;
        background-color: #73B5F6;
        color: #fff;
        font-size: 0.9em;
        border: 0;
        border-radius: 3px;
        cursor: pointer;
      }
      main {
        padding: 15px;
      }
    </style>

    <div>
      <capacitor-welcome-titlebar>
        <h1>App</h1>
      </capacitor-welcome-titlebar>

      <main>
        <p>Camera test:</p>
        <button class="button" id="take-photo">Take Photo</button>
        <img id="image" style="max-width: 100%">
      </main>
    </div>
    `;
    }

    connectedCallback() {
      const self = this;

      self.shadowRoot.querySelector('#take-photo').addEventListener('click', async () => {
        try {
          const photo = await Camera.getPhoto({
            resultType: 'uri',
          });

          const image = self.shadowRoot.querySelector('#image');
          if (!image) return;

          image.src = photo.webPath;
        } catch (e) {
          console.warn('User cancelled', e);
        }
      });
    }
  }
);

window.customElements.define(
  'capacitor-welcome-titlebar',
  class extends HTMLElement {
    constructor() {
      super();
      const root = this.attachShadow({ mode: 'open' });

      root.innerHTML = `
    <style>
      :host {
        display: block;
        padding: 15px;
        text-align: center;
        background-color: #73B5F6;
        color: #fff;
      }
    </style>
    <slot></slot>
    `;
    }
  }
);