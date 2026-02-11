# Aurora Image Viewer

A small Flutter app that fetches a random image from an API, displays it in a square frame, and adapts the background color to the image. Tap **Another** to load a new image.

---

## Demo

- **App demo video:** A short screen recording of the app is provided as **[app_demo.webm](app_demo.webm)** in the repository root. It shows loading a random image, tapping **Another**, and the background adapting to the image.

---

## How to run

The project uses [FVM](https://fvm.app/) for the Flutter SDK version.

```bash
# Use the Flutter version defined in .fvmrc (optional if FVM is already set up)
fvm use

# Install dependencies
fvm flutter pub get

# Run the app
fvm flutter run
```

Without FVM, use `flutter` instead of `fvm flutter` (ensure your Flutter version matches the project).

---

## How the project works

- **UI:** A single screen with a centered square image, an **Another** button, and a background that shows a heavily blurred, darkened version of the same image for an immersive effect.
- **Data:** The app calls `GET /image/` on a configurable API; the response contains a single image URL. Returned URLs are validated to ensure they are **HTTPS** and hosted on an **allowed Unsplash domain** before being used or probed. When the user taps **Another**, if the API returns the same URL as the current image, the app refetches (up to a configured limit) until it gets a different one. Before showing any URL, the app checks that it is reachable (e.g. HEAD request) and retries with a new URL if not.
- **State:** Handled by a **Cubit** (`ImageViewerCubit`). States: `Initial` → `Loading` → `Loaded` (image URL) or `Error`.
- **Background:** Instead of manually extracting a dominant color, the app renders the same image full-screen behind the content, applies a strong blur and a dark overlay, and animates transitions. This keeps the UI responsive and the implementation simple while still making the background feel tightly connected to the image.

### High-level architecture

```mermaid
flowchart LR
  subgraph UI
    Page[ImageViewerPage]
    View[ImageViewerView]
    Widgets[Widgets]
  end
  subgraph Logic
    Cubit[ImageViewerCubit]
  end
  subgraph Data
    Service[ImageService]
    API[API]
  end
  Page --> View
  View --> Widgets
  View --> Cubit
  Cubit --> Service
  Service --> API
```

### State flow

```mermaid
stateDiagram-v2
  [*] --> Initial
  Initial --> Loading: fetchRandomImage()
  Loading --> Loaded: URL reachable
  Loading --> Error: API error or URL unreachable
  Loaded --> Loading: fetchRandomImage() / Another
  Error --> Loading: retry()
```

### Fetch and display flow

```mermaid
sequenceDiagram
  participant User
  participant Cubit
  participant Service
  participant API

  User->>Cubit: fetchRandomImage() / Another
  Cubit->>Cubit: emit Loading
  loop until different URL or max retries
    Cubit->>Service: fetchRandomImage()
    Service->>API: GET /image/
    API-->>Service: { url }
    Service-->>Cubit: url
    Note over Cubit: If same as current image, retry
  end
  Cubit->>Service: isImageUrlReachable(url)
  Service->>API: HEAD url
  API-->>Service: 2xx / 4xx
  Service-->>Cubit: true / false
  alt URL reachable
    Cubit->>Cubit: emit Loaded(url)
  else URL not reachable
    Cubit->>Cubit: retry or emit Error
  end
  Cubit-->>User: UI updates
```
