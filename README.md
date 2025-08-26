
An iOS app built using MVVM + Clean Architecture with Dependency Injection for better testability and maintainability.  
Displays portfolio holdings, summary values, and supports expand/collapse UI.

---

## 📂 Folder Structure

```

PortfolioApp/
│
├── Core/
│   ├── Networking/        # HTTP client, API constants
│   ├── Resources/         # Assets.xcassets, Info.plist
│
├── Features/
│   └── Portfolio/
│       ├── Data/
│       │   ├── DTOs/              # Data Transfer Objects
│       │   ├── Sources/           # Remote data sources
│       │   ├── Repositories/      # Repository implementations
│       ├── Domain/
│       │   ├── Entities/          # Models
│       │   ├── UseCases/          # Business logic
│       ├── Presentation/
│           ├── ViewModels/        # HoldingsViewModel
│           ├── Views/             # UIViews (SummaryView, PortfolioHeaderView)
│           ├── ViewControllers/   # HoldingsViewController
│
└── README.md

````

---

## 🛠 Architecture

We follow **MVVM + Clean Architecture** principles:

1. **Domain Layer**  
   - Pure business logic (Entities + Use Cases)
2. **Data Layer**  
   - Handles API calls and maps DTOs to Entities
3. **Presentation Layer**  
   - UIKit Views, ViewModels, and Controllers
4. **Core**  
   - Reusable components (networking, constants)

---

## 🔄 Dependency Injection

The `SceneDelegate` builds the dependency graph:

```swift
let http = URLSessionHTTPClient()
let remote = PortfolioRemoteDataSource(http: http)
let repo = PortfolioRepositoryImpl(remote: remote)
let getHoldings = GetHoldingsUseCase(repo: repo)
let vm = HoldingsViewModel(getHoldings: getHoldings)
let rootVC = HoldingsViewController(viewModel: vm)
window.rootViewController = UINavigationController(rootViewController: rootVC)
````

---

## 🚀 How to Run

1. Clone the repository
2. Open `PortfolioApp.xcodeproj` in Xcode 15+
3. Ensure the deployment target matches your device/simulator
4. Build & Run (`Cmd + R`)

---

## 🌐 API

* Base URL:

  ```
  https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/
  ```
* The API returns JSON containing portfolio holdings.

---

## 🎨 UI Features

* **Portfolio Header** with profile image & search
* **Summary View** with expand/collapse chevron
* **Holdings List** with table view
* Light & Dark mode support

---

## 📸 Screenshots
![Holdings Screen](https://raw.githubusercontent.com/SupermanVin/VinothHoldings/main/VinothHoldingDemo/Docs/Screenshots/holdings.png)


---

## 🧪 Testing

* ViewModels can be tested by injecting mock use cases
* No direct network calls in tests (use `MockPortfolioRepository`)


