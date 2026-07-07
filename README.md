# Contacts & Messages App

**Author: HYNDI ELMEHDI**

---

A responsive and elegant Flutter application designed to manage contacts and facilitate chat messaging, powered by a RESTful JSON backend.

The application features:
- **Basic Authentication**: Users must sign in to access the application.
- **Contact Filtering Tabs**: View contacts divided into tabs: All, Students, Professors, and Developers.
- **Real-Time Chat Workflow**: A chat screen showing message history with specialized chat bubbles for sent and received messages, and an automated reply simulator.
- **Dynamic Configuration**: An easy-to-use dialog to configure the backend API host (crucial for connecting from Android/iOS emulators).

---

## Project Architecture

The application follows the **Model-View-Service** (MVS) design pattern to ensure clean separation of concerns, scalability, and ease of testing.

### Folder Structure

```
contacts_msg_app/
├── db.json                      # Local mock database for json-server
├── README.md                    # Project documentation (this file)
├── pubspec.yaml                 # Dependencies configuration (http, intl)
├── lib/
│   ├── main.dart                # Application entry point, styling, and navigation
│   ├── models/
│   │   ├── contact.dart         # Contact data model (Page 141)
│   │   └── message.dart         # Message data model (Page 141-142)
│   ├── services/
│   │   └── api_service.dart     # Service handling HTTP API calls
│   └── views/
│       ├── login_view.dart      # Basic login screen
│       ├── home_view.dart       # Main contact listing screen with tabs
│       └── chat_view.dart       # High-fidelity chat bubble screen
```

### Component Details

1. **Models**:
   - `Contact`: Represents a contact object containing `id`, `name`, `profile` image URL, `type` (Student, Professor, Developer), and `score`.
   - `Message`: Represents a chat message record containing `id`, `contactID`, `dateTime`, `type` (sent/received), and `message` text.

2. **Services (`ApiService`)**:
   - Interacts with the backend `json-server` via HTTP.
   - Exposes methods for: `fetchContacts()`, `fetchMessagesForContact(int id)`, `sendMessage(Message msg)`, and `authenticate(user, pass)`.

3. **Views**:
   - `LoginView`: A validated form that authenticates credentials locally (default user: `admin`/`admin`).
   - `HomeView`: Organizes contacts across 4 distinct filter tabs (*All, Students, Professors, Developers*). Includes a sidebar navigation drawer showing user profile and a settings option to modify the backend address.
   - `ChatView`: Displays conversations in a speech-bubble format (right-aligned orange bubbles for sent, left-aligned grey bubbles for received). Triggers simulated replies from contact personas.

---

## Application Workflow

```
  [ LoginView ]
        │  (Validate credentials: admin/admin)
        ▼
  [ HomeView ]
   ├── Tabs: All / Students / Professors / Developers
   ├── Drawer (User details: HYNDI ELMEHDI, Logout)
   └── Tap on a contact card
        ▼
  [ ChatView ]
   ├── Load chat history from json-server
   ├── Send a message (POST /messages)
   └── Receive simulated reply after 1 second
```

---

## Getting Started

### 1. Run the Backend (json-server)

You need to have `node` and `npm` installed. Start the local server using the `db.json` database file located in the root of the project:

```bash
# If json-server is installed globally:
json-server --watch db.json -H 0.0.0.0

# Alternatively, run using npx:
npx json-server --watch db.json -H 0.0.0.0
```

> **Note**: The `-H 0.0.0.0` flag binds the server to all network interfaces, which allows emulators and physical devices on your local network to connect.

### 2. Configure and Run the Flutter App

1. Navigate to the project directory:
   ```bash
   cd contacts_msg_app
   ```
2. Retrieve the Dart dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application on your device or emulator:
   ```bash
   flutter run
   ```

### 3. Connect the App to the Server

- By default, the application looks for `http://localhost:3000`.
- **If you are using an Android emulator**: Tap the gear (settings) icon at the top right of the Login or Home page and change the URL to `http://10.0.2.2:3000` (the standard address to communicate with your host machine).
- Log in with the following default credentials:
  - **Username**: `admin`
  - **Password**: `admin`
