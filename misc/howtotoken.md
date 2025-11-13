## Finding Your Discord Token

**Warning:** A token is an authentication key tied to your session. Leaking it allows anyone to access your account without needing to login. Never make your token public. If unsure, you can reset all of your tokens by changing your discord password.

1. Open Discord in a web browser or in the desktop app.
2. Open Developer Tools (F12 or Ctrl+Shift+I)
3. Go to the Network tab
4. Open an unloaded conversation
5. Filter the results to find the `messages?limit=50` request
6. Check the request headers for the `Authorization` header. It will contain your token.