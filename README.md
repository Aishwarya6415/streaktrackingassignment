# Streak Tracking app

Streak Tracking app developed with Flutter frontend and Express.js backend.

To start frontend debug server, 
```bash
    cd frontend
    flutter run -d web-server --web-port 3001 --web-hostname 0.0.0.0
```

To start backend server,
```bash
    cd backend
    npm start
```

CORS is enabled on the backend to allow requests from any port of the hosts `localhost` and `127.0.0.1`(where the frontend will make requests from).