// Cloudflare Worker for AgapAI Session Sharing
// Matches the AgapAI app design theme
// Deploy this at: https://workers.cloudflare.com/

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const sessionId = url.searchParams.get("id");

    // If no session ID, return error page
    if (!sessionId) {
      return new Response(buildErrorPage("Invalid Link", "Session ID is missing from the link."), {
        status: 400,
        headers: {
          "Content-Type": "text/html; charset=utf-8",
        },
      });
    }

    // Check if request is from mobile device
    const userAgent = request.headers.get("user-agent") || "";
    const isMobile = /iPhone|iPad|Android/i.test(userAgent);

    // Build deep link URL
    const deepLink = `agapai://session/${sessionId}`;
    const fallbackUrl = "https://agapai.app";

    let html;

    // Return different pages based on device
    if (isMobile) {
      html = buildMobilePage(sessionId, deepLink, fallbackUrl);
    } else {
      html = buildDesktopPage(sessionId, deepLink, request.url);
    }

    return new Response(html, {
      status: 200,
      headers: {
        "Content-Type": "text/html; charset=utf-8",
        "Cache-Control": "public, max-age=3600",
      },
    });
  },
};

// Mobile page with auto-redirect - AgapAI branded
function buildMobilePage(sessionId, deepLink, fallbackUrl) {
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Opening AgapAI...</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Work+Sans:wght@400;600;700&display=swap" rel="stylesheet">
  <style>
    * { 
      margin: 0; 
      padding: 0; 
      box-sizing: border-box; 
    }
    body {
      font-family: 'Work Sans', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      background: #F5F5FA;
      color: #1E1E1E;
      display: flex;
      align-items: center;
      justify-content: center;
      min-height: 100vh;
      padding: 20px;
    }
    .container {
      max-width: 400px;
      width: 100%;
      background: white;
      padding: 48px 32px;
      border-radius: 12px;
      box-shadow: 0 4px 16px rgba(9, 63, 180, 0.08);
      text-align: center;
    }
    .logo {
      font-size: 42px;
      font-weight: 700;
      color: #093FB4;
      margin-bottom: 32px;
      letter-spacing: -0.5px;
    }
    h1 { 
      font-size: 24px;
      font-weight: 600;
      color: #1E1E1E;
      margin-bottom: 12px;
      letter-spacing: -0.3px;
    }
    p { 
      font-size: 16px;
      color: #A4A4A4;
      margin-bottom: 32px;
      line-height: 1.5;
    }
    .button {
      display: inline-block;
      background: #093FB4;
      color: white;
      padding: 16px 32px;
      border-radius: 10px;
      text-decoration: none;
      font-weight: 600;
      font-size: 16px;
      transition: all 0.2s ease;
      box-shadow: 0 2px 8px rgba(9, 63, 180, 0.2);
    }
    .button:hover { 
      background: #072d8a;
      transform: translateY(-2px);
      box-shadow: 0 4px 12px rgba(9, 63, 180, 0.3);
    }
    .button:active {
      transform: translateY(0);
    }
    .spinner {
      border: 3px solid #EAEAEA;
      border-radius: 50%;
      border-top: 3px solid #093FB4;
      width: 48px;
      height: 48px;
      animation: spin 0.8s linear infinite;
      margin: 24px auto;
    }
    @keyframes spin {
      0% { transform: rotate(0deg); }
      100% { transform: rotate(360deg); }
    }
    .link {
      color: #093FB4;
      text-decoration: none;
      font-weight: 600;
      border-bottom: 1px solid #093FB4;
    }
    .link:hover {
      opacity: 0.8;
    }
    .footer-text {
      margin-top: 24px;
      font-size: 14px;
      color: #A4A4A4;
    }
  </style>
  <script>
    // Attempt to open the app immediately
    window.location.href = '${deepLink}';
    
    // Show manual button after 3 seconds if app didn't open
    setTimeout(function() {
      document.getElementById('loading').style.display = 'none';
      document.getElementById('manual').style.display = 'block';
    }, 3000);
  </script>
</head>
<body>
  <div class="container">
    <div class="logo">AgapAI</div>
    
    <div id="loading">
      <h1>Opening Session...</h1>
      <div class="spinner"></div>
      <p>Redirecting to AgapAI app</p>
    </div>
    
    <div id="manual" style="display: none;">
      <h1>Open in App</h1>
      <p>If the app didn't open automatically, tap the button below:</p>
      <a href="${deepLink}" class="button">Open AgapAI</a>
      <p class="footer-text">
        Don't have the app? 
        <a href="${fallbackUrl}" class="link">Download here</a>
      </p>
    </div>
  </div>
</body>
</html>`;
}

// Desktop page with QR code - AgapAI branded
function buildDesktopPage(sessionId, deepLink, requestUrl) {
  // QR code should contain the website URL, not the deep link
  // This way when scanned, it opens the browser which then redirects to the app
  const qrCodeUrl = `https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=${encodeURIComponent(requestUrl)}&margin=10`;
  
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Open AgapAI Session</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Work+Sans:wght@400;600;700&display=swap" rel="stylesheet">
  <style>
    * { 
      margin: 0; 
      padding: 0; 
      box-sizing: border-box; 
    }
    body {
      font-family: 'Work Sans', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      background: linear-gradient(135deg, #093FB4 0%, #0652e8 100%);
      color: white;
      display: flex;
      align-items: center;
      justify-content: center;
      min-height: 100vh;
      padding: 20px;
    }
    .container {
      max-width: 520px;
      width: 100%;
      background: white;
      padding: 48px 40px;
      border-radius: 16px;
      box-shadow: 0 8px 32px rgba(0, 0, 0, 0.15);
      text-align: center;
    }
    .logo {
      font-size: 48px;
      font-weight: 700;
      color: #093FB4;
      margin-bottom: 32px;
      letter-spacing: -0.5px;
    }
    h1 { 
      font-size: 28px;
      font-weight: 600;
      color: #1E1E1E;
      margin-bottom: 16px;
      letter-spacing: -0.3px;
    }
    p { 
      font-size: 16px;
      color: #A4A4A4;
      margin-bottom: 32px;
      line-height: 1.6;
    }
    .qr-container {
      background: #F5F5FA;
      padding: 24px;
      border-radius: 12px;
      display: inline-block;
      margin-bottom: 24px;
      box-shadow: 0 2px 8px rgba(9, 63, 180, 0.08);
    }
    .qr-code {
      background: white;
      padding: 16px;
      border-radius: 10px;
      display: inline-block;
      box-shadow: 0 1px 4px rgba(0, 0, 0, 0.1);
    }
    .qr-code img {
      display: block;
      border-radius: 6px;
    }
    .session-info {
      background: #F5F5FA;
      padding: 16px 20px;
      border-radius: 10px;
      margin-top: 24px;
    }
    .session-label {
      font-size: 12px;
      font-weight: 600;
      color: #A4A4A4;
      text-transform: uppercase;
      letter-spacing: 0.5px;
      margin-bottom: 8px;
    }
    .session-id {
      font-family: 'Courier New', monospace;
      background: white;
      color: #1E1E1E;
      padding: 12px 16px;
      border-radius: 8px;
      font-size: 14px;
      word-break: break-all;
      border: 1px solid #EAEAEA;
    }
    .footer-text {
      margin-top: 32px;
      font-size: 14px;
      color: #A4A4A4;
      line-height: 1.6;
    }
    .icon {
      display: inline-block;
      width: 56px;
      height: 56px;
      background: linear-gradient(135deg, #093FB4 0%, #0652e8 100%);
      border-radius: 12px;
      margin-bottom: 24px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 28px;
      box-shadow: 0 4px 12px rgba(9, 63, 180, 0.2);
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="logo">AgapAI</div>
    <h1>Open Session on Mobile</h1>
    <p>Scan this QR code with your mobile device to open the session in the AgapAI app</p>
    
    <div class="qr-container">
      <div class="qr-code">
        <img src="${qrCodeUrl}" alt="QR Code" width="220" height="220" />
      </div>
    </div>
    
    <div class="session-info">
      <div class="session-label">Session ID</div>
      <div class="session-id">${sessionId}</div>
    </div>
    
    <p class="footer-text">
      📱 Make sure you have the AgapAI app installed on your mobile device<br>
      Open your camera app and point it at the QR code
    </p>
  </div>
</body>
</html>`;
}

// Error page - AgapAI branded
function buildErrorPage(title, message) {
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${title}</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Work+Sans:wght@400;600;700&display=swap" rel="stylesheet">
  <style>
    * { 
      margin: 0; 
      padding: 0; 
      box-sizing: border-box; 
    }
    body {
      font-family: 'Work Sans', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      background: #F5F5FA;
      color: #1E1E1E;
      display: flex;
      align-items: center;
      justify-content: center;
      min-height: 100vh;
      padding: 20px;
    }
    .container {
      max-width: 400px;
      width: 100%;
      background: white;
      padding: 48px 32px;
      border-radius: 12px;
      box-shadow: 0 4px 16px rgba(9, 63, 180, 0.08);
      text-align: center;
    }
    .error-icon {
      width: 64px;
      height: 64px;
      background: #EAEAEA;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
      margin: 0 auto 24px;
      font-size: 32px;
    }
    h1 { 
      font-size: 24px;
      font-weight: 600;
      color: #1E1E1E;
      margin-bottom: 12px;
      letter-spacing: -0.3px;
    }
    p { 
      font-size: 16px;
      color: #A4A4A4;
      line-height: 1.6;
    }
    .logo {
      font-size: 32px;
      font-weight: 700;
      color: #093FB4;
      margin-bottom: 32px;
      letter-spacing: -0.5px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="logo">AgapAI</div>
    <div class="error-icon">⚠️</div>
    <h1>${title}</h1>
    <p>${message}</p>
  </div>
</body>
</html>`;
}
