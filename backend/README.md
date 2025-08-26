# Backend

Express.js backend for the Streak Tracking app. Handles only one user using a data store.

Start by:
```bash
    npm start
```

For hot reloading
```bash
    npm run start-devel
```

For demo purposes, POST request to `/check-in` can take in a date optionally. If date is not provided in the request body, then current date in UTC is used. In production, users should not be able to manually provide a date.

On Windows PowerShell:
```powershell
    Invoke-WebRequest -Uri "http://localhost:3000/check-in" `
    -Method POST `
    -ContentType "application/json" `
    -Body '{"timestamp":"2025-08-27"}'
```
On Linux Bash with curl:
```bash
    curl -X POST "http://localhost:3000/check-in" \
  -H "Content-Type: application/json" \
  -d '{"timestamp":"2025-08-27"}'
```