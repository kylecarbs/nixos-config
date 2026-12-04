# Legacy Google API settings for Chromium; no host currently imports this overlay.
# The OAuth client ID/secret match Chrome's bundled shared application credentials,
# not personal Google account tokens. The API key's origin has not been verified.
self: super: {
  chromium = super.chromium.overrideAttrs (oldAttrs: {
    buildCommand = oldAttrs.buildCommand + ''
      wrapProgram $out/bin/chromium \
        --set GOOGLE_API_KEY "AIzaSyCkfPOPZXDKNn8hhgu3JrA62wIgC93d44k" \
        --set GOOGLE_DEFAULT_CLIENT_ID "77185425430.apps.googleusercontent.com" \
        --set GOOGLE_DEFAULT_CLIENT_SECRET "OTJgUOQcT7lO7GsGZq2G4IlT"
    '';
  });
}
