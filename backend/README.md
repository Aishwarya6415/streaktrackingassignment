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

POST request to `/check-in` can take in a timestamp optionally:

On Windows PowerShell
```powershell
    Invoke-WebRequest -Uri "http://localhost:3000/check-in" `
    -Method POST `
    -ContentType "application/json" `
    -Body '{"timestamp":"2025-08-27"}'
```
On Linux Bash with curl
```bash
    curl -X POST "http://localhost:3000/check-in" \
  -H "Content-Type: application/json" \
  -d '{"timestamp":"2025-08-27"}'
```