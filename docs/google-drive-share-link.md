# Create a Google Drive share link

1. In the [Google Cloud Console](https://console.cloud.google.com/), select a
   project, enable the **Google Drive API**, and configure an OAuth consent
   screen and OAuth client.
2. Get an access token for the scope
   `https://www.googleapis.com/auth/drive.file`. For a quick local test, use
   [OAuth 2.0 Playground](https://developers.google.com/oauthplayground/):
   authorize the scope, grant consent, and exchange the authorization code for
   tokens. The `access_token` is the value to use. It expires; obtain a new one
   when it does.
3. Upload the file's raw bytes:

   ```http
   POST https://www.googleapis.com/upload/drive/v3/files?uploadType=media&fields=id,webViewLink
   Authorization: Bearer ACCESS_TOKEN
   Content-Type: MIME_TYPE
   ```

   Keep the response's `id` (and `webViewLink`, if returned).
4. Allow anyone with the link to read the file:

   ```http
   POST https://www.googleapis.com/drive/v3/files/FILE_ID/permissions
   Authorization: Bearer ACCESS_TOKEN
   Content-Type: application/json

   {"role":"reader","type":"anyone"}
   ```

5. Use the returned `webViewLink`, or construct
   `https://drive.google.com/file/d/FILE_ID/view`.

For local development only, put the current access token in the untracked
`.env` file as `GOOGLE_DRIVE_ACCESS_TOKEN=...`. Do not commit it. An app-bundled
`.env` value is extractable and access tokens expire, so production apps should
obtain tokens through a proper sign-in flow or perform Drive uploads on a
backend. Never put a refresh token in the app. A `403` can also mean the
account's Workspace administrator disallows public link sharing.
