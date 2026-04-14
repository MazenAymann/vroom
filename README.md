# VROOM

Flutter chat client for browsing conversations, loading message history, and exchanging messages over a WebSocket connection.

## Overview

VROOM is a mobile-first Flutter app that connects to a backend chat service through:

- REST APIs for chat and message history
- WebSocket for realtime delivery, acknowledgements, and status updates
- Secure local token storage for authenticated requests

The current app flow is:

1. Seed a development access token on startup
2. Load the chat list from the backend
3. Open a conversation and fetch message history
4. Connect to the chat WebSocket
5. Send messages with optimistic UI updates
6. Receive delivery, ack, and status events in realtime

## Features

- Chat list screen
- Chat message screen
- Pull-to-refresh for chats and messages
- Optimistic message sending
- WebSocket reconnect handling
- Secure token persistence with `flutter_secure_storage`
- Built-in request inspector for debugging
- Dark Material 3 UI

## Tech Stack

- Flutter
- Dart
- `flutter_bloc`
- `http`
- `web_socket_channel`
- `flutter_secure_storage`
- `requests_inspector`

## Project Structure

```text
lib/
├── api/         # REST client, API config, token storage, dev auth seed
├── models/      # Chat, message, and paging models
├── ui/          # Chats screen, messages screen, and UI widgets
├── ws/          # WebSocket client and WS message models
├── app.dart     # App theme and root MaterialApp
└── main.dart    # App bootstrap and dev token seeding
```

## Requirements

- Flutter SDK
- Dart SDK
- A running VROOM backend reachable from your device or emulator

## Local Setup

1. Install dependencies:

```bash
flutter pub get
```

2. Update backend configuration if needed:

- REST base URL: `lib/api/api_config.dart`
- WebSocket endpoint: `lib/ws/chat_ws_client.dart`

3. Configure authentication:

- Development token seed: `lib/api/dev_auth_seed.dart`
- Tokens are stored locally through `TokenStore`

4. Run the app:

```bash
flutter run
```

## Backend Expectations

The app currently expects a backend that exposes:

- `GET /api/v1/chats`
- `GET /api/v1/chats/{chatId}/messages`
- Bearer-token authenticated endpoints for REST and WebSocket access
- WebSocket endpoint at `/ws/chat`

The default configuration points to a local-network host:

- HTTP: `http://192.168.1.190:8082`
- WS: `ws://192.168.1.190:8082/ws/chat`

If you run the backend on another machine, port, or emulator alias, update those values before starting the app.

## WebSocket (Realtime) Explained

VROOM uses a WebSocket connection for realtime chat events (new messages, delivery/ack updates, status changes). The WebSocket client lives in `lib/ws/chat_ws_client.dart` and the message schema is in `lib/ws/ws_models.dart`.

- **Endpoint**: `ws://192.168.1.190:8082/ws/chat` (change in `ChatWsClient` if needed)
- **Auth**:
  - On mobile/desktop, the client sends `Authorization: Bearer <token>` as a WebSocket header (token comes from `TokenStore`).
  - On web, custom headers aren’t supported by browsers, so the current implementation effectively connects without auth headers (you’d typically switch to a query-param token for web).
- **Message format**: JSON objects with a `type` field (strings like `CHAT`, `ACK`, `DELIVERY`, etc.).

### Client → Server (`WsInboundMessage`)

The app sends JSON like:

```json
{
  "type": "CHAT",
  "chatId": 123,
  "messageClientId": "c_1710000000000",
  "messageType": "TEXT",
  "content": "Hello"
}
```

Common outbound message `type`s:

- **`CHAT`**: send a message (includes `chatId`, `messageClientId`, `content`)
- **`READ_RECEIPT`**: mark a chat as read (sent right after messages load)
- **`PING`** / **`PONG`**: keepalive

### Server → Client (`WsOutboundMessage`)

The server sends JSON that is parsed into `WsOutboundMessage`. Depending on `type`, fields may include:

- **`chatId`**: which conversation the event belongs to
- **`messageId`**: server-assigned message id
- **`messageClientId`**: the temporary client id used for optimistic UI + matching `ACK`
- **`senderId`**, **`senderDisplayName`**, **`content`**, **`messageType`**
- **`status`**: `SENT` / `DELIVERED` / `READ`
- **`newStatus`**: used for `STATUS_UPDATE`
- **`createdAt`**: ISO8601 timestamp string

The app listens to these event `type`s:

- **`CHAT` / `DELIVERY`**: add/update a message in the UI
- **`ACK`**: confirms a previously sent message (matches by `messageClientId`)
- **`STATUS_UPDATE`**: updates an existing message’s status (delivered/read)
- **`PING`**: the client automatically replies with `PONG`
- **`ERROR`**: error event from the server (currently ignored by the UI)

### Keepalive + Reconnect

- **Keepalive**: the client sends a `PING` every 25 seconds.
- **Reconnect**: if the socket closes or errors and the user didn’t explicitly close it, the client waits ~2 seconds and calls `connect()` again.

## Development Notes

- `main.dart` seeds a development access token on startup.
- `ChatMessagesCubit` applies optimistic UI updates before server acknowledgement.
- `ChatWsClient` keeps the socket alive with ping messages and attempts reconnects after disconnects.
- Requests Inspector is enabled to help debug network traffic during development.

## Before Publishing

Before making this repository public, review these files carefully:

- `lib/api/dev_auth_seed.dart`
- `lib/api/api_config.dart`
- `lib/ws/chat_ws_client.dart`

Recommended cleanup:

- Remove or replace the hardcoded development access token
- Replace local IP addresses with environment-specific configuration
- Confirm no private backend details should be exposed publicly

## Useful Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Status

This repository is currently set up for development against a specific backend environment and may need small configuration changes before running on another machine.
