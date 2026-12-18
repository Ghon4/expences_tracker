# Expense Tracker Lite

![tests](https://github.com/Ghon4/expences_tracker/actions/workflows/tests.yml/badge.svg)
A modern, feature-rich Flutter application for tracking your expenses and income with multi-currency support, receipt attachments, and comprehensive data export capabilities.

## Screenshots

<div align="center">

### Dashboard
<img src="docs/screenshots/dashboard.png" alt="Dashboard" width="300"/>

*The dashboard provides an overview of your financial status with balance, income, and expenses displayed in an expandable card. Recent expenses are shown below with quick access to filtering options.*

<br/>

### Add Expense
<img src="docs/screenshots/add_expense.png" alt="Add Expense" width="300"/>

*Add new expenses or income entries with support for multiple currencies, categories, date selection, notes, and receipt attachments.*

<br/>

### Profile
<img src="docs/screenshots/profile.png" alt="Profile" width="300"/>

*View comprehensive statistics about your financial data and export your expenses to CSV or PDF formats.*

</div>

## Features

### Core Features

- **Expense and Income Tracking**
  - Track both expenses and income transactions
  - Support for custom notes on each transaction
  - Automatic timestamp tracking (created/updated dates)

- **Multi-Currency Support**
  - Add expenses in any supported currency
  - Automatic conversion to USD using real-time exchange rates
  - Exchange rates cached locally for offline access
  - Support for 150+ currencies via ExchangeRate API

- **Category Management**
  - 7 default categories: Groceries, Entertainment, Transport, Rent, Shopping, Gas, Bills
  - Create custom categories with custom icons
  - Category icons and colors for visual organization

- **Receipt Attachment**
  - Attach receipts via camera (take photo)
  - Attach receipts from gallery
  - Attach files from device storage
  - Receipts stored locally and linked to expenses

- **Date Filtering**
  - Filter by "This Month" (default)
  - Filter by "Last 7 Days"
  - Custom date range selection
  - Filters apply to dashboard, expenses list, and exports

- **Dashboard Overview**
  - Expandable balance card showing total balance, income, and expenses
  - Recent expenses list (last 5 transactions)
  - Quick filter access
  - Real-time updates as expenses are added

- **Expenses List**
  - Paginated list view of all expenses
  - Sortable by date (newest first)
  - Pull-to-refresh functionality
  - Filter support with date ranges

- **Profile Statistics**
  - Total income display
  - Total expenses display
  - Net balance calculation
  - Transaction count
  - Category count

- **Data Export**
  - Export to CSV format with all expense details
  - Export to PDF format with statistics and expense list
  - Share exported files directly from the app
  - Export includes: date, type, category, amount (original currency), currency code, amount (USD), and notes

### Technical Features

- **Local Storage**
  - Hive database for fast, local data persistence
  - No cloud sync required - all data stored on device
  - Efficient data models with type-safe adapters

- **Real-Time Exchange Rates**
  - Integration with ExchangeRate API (exchangerate-api.com)
  - Automatic rate fetching when needed
  - Cached rates for offline use

- **State Management**
  - BLoC (Business Logic Component) pattern
  - Reactive UI updates
  - Separation of business logic and presentation

- **Clean Architecture**
  - Feature-based project structure
  - Repository pattern for data access
  - Separation of concerns (data, domain, presentation layers)

## Architecture

### Project Structure

The project follows a clean, feature-based architecture:

```
lib/
├── main.dart                 # App entry point
├── src/
│   ├── app/                  # App-level configuration
│   ├── bootstrap.dart        # Initialization logic
│   ├── core/                 # Shared utilities and constants
│   │   ├── constants/        # App colors, styles, category icons
│   │   ├── design_system/    # Reusable UI components
│   │   ├── theme/            # App theme configuration
│   │   └── utils/            # Utility functions
│   ├── data/                 # Data layer
│   │   ├── models/           # Data models (Expense, Category, etc.)
│   │   ├── repositories/     # Repository implementations
│   │   ├── services/         # External services (export, exchange rates)
│   │   └── data_sources/     # Hive box names and data sources
│   └── features/             # Feature modules
│       ├── add_expense/      # Add expense feature
│       ├── dashboard/        # Dashboard feature
│       ├── expenses/         # Expenses list feature
│       ├── filters/          # Filter functionality
│       ├── profile/          # Profile feature
│       └── shell/            # Main navigation shell
└── test/                     # Test files
```

### Design Patterns

**BLoC Pattern**
- Each feature has its own BLoC for state management
- Events trigger state changes
- UI reacts to state changes reactively

**Repository Pattern**
- Abstract repositories define data access interfaces
- Hive-based implementations provide local storage
- Easy to swap implementations for testing or different storage backends

**Feature-Based Organization**
- Each feature is self-contained with its own BLoC, views, and widgets
- Features can be developed and tested independently
- Clear separation of concerns

### Data Flow

1. **User Action** → Triggers BLoC Event
2. **BLoC Event** → Processes business logic, calls Repository
3. **Repository** → Accesses Hive database or external services
4. **Repository** → Returns data/stream
5. **BLoC** → Emits new State
6. **UI** → Reacts to State change and updates

### State Management Approach

**BLoC (Business Logic Component) Pattern**

The app uses the BLoC pattern for state management, providing a clear separation between business logic and UI:

- **Events**: User actions trigger events (e.g., `AddExpenseSubmitted`, `DashboardFilterChanged`)
- **BLoC**: Processes events, performs business logic, and interacts with repositories
- **States**: Immutable state objects that represent the current UI state
- **Streams**: BLoCs emit states through streams, allowing reactive UI updates

**Key Benefits:**
- Testable business logic (BLoCs can be tested independently)
- Predictable state changes
- Easy to debug with BLoC DevTools
- Reusable business logic across different UI implementations

**Example Flow:**
```dart
// Event
AddExpenseSubmitted(amount: 100, currency: 'USD', ...)

// BLoC processes
→ Validates input
→ Converts currency via CurrencyRepository
→ Saves expense via ExpenseRepository
→ Emits success state

// UI reacts
→ Shows success message
→ Navigates back
→ Dashboard updates automatically via stream subscription
```

## API Integration

### ExchangeRate API Implementation

The app integrates with the ExchangeRate API (https://api.exchangerate-api.com/v4) for real-time currency conversion.

**Implementation Details:**

1. **Service Layer** (`lib/src/data/services/exchange_rate_service.dart`)
   - Uses `http` package for API calls
   - Base URL: `https://api.exchangerate-api.com/v4/latest/{baseCurrency}`
   - Fetches exchange rates for a base currency and returns rates for all supported currencies
   - Handles errors with custom `ExchangeRateException`

2. **Repository Layer** (`lib/src/data/repositories/currency_repository.dart`)
   - `HiveCurrencyRepository` wraps the service
   - Implements caching strategy:
     - Fetches rate from API when needed
     - Stores rate in Hive database (`CurrencyRate` model)
     - Uses cached rate if available (no expiration check - rates are cached indefinitely)
   - Conversion method: `convert(amount, from, to)` returns converted amount

3. **Usage Flow:**
   ```
   User enters expense in EUR
   → AddExpenseBloc calls CurrencyRepository.convert()
   → Repository checks Hive cache for EUR→USD rate
   → If not cached, fetches from ExchangeRate API
   → Stores rate in Hive for future use
   → Returns converted USD amount
   → Expense saved with both original amount and USD equivalent
   ```

4. **Error Handling:**
   - Network errors: User-friendly message displayed
   - Invalid currency: Error message with suggestion to try different currency
   - API failures: Graceful degradation with error state

5. **Offline Support:**
   - Once a rate is fetched, it's cached in Hive
   - App can convert currencies offline using cached rates
   - No expiration on cached rates (assumes rates don't change frequently for user's use case)

**API Details:**
- **Endpoint**: `GET /v4/latest/{baseCurrency}`
- **Response**: JSON with `base` currency and `rates` object
- **No API Key Required**: Free tier doesn't require authentication
- **Rate Limits**: Free tier has rate limits (not explicitly handled in current implementation)

## Pagination Strategy

### Local Pagination (Not API-Based)

The app implements **client-side pagination** using local Hive storage, not server-side API pagination.

**Implementation:**

1. **Repository Level** (`lib/src/data/repositories/expense_repository.dart`)
   ```dart
   Future<List<Expense>> fetch({
     int page = 0,
     int pageSize = 10,
     FilterRange? filter,
   })
   ```
   - Loads all expenses from Hive into memory
   - Applies date filter if provided
   - Sorts by date (newest first)
   - Calculates pagination: `skip(page * pageSize).take(pageSize)`

2. **BLoC Level** (`lib/src/features/expenses/bloc/expense_list_bloc.dart`)
   - Page size: 10 items per page
   - Tracks current page number
   - Detects end of list when returned items < page size
   - Supports "load more" on scroll

3. **Why Local Pagination?**
   - All data stored locally in Hive
   - No backend API to paginate from
   - Fast access to local database
   - Simple implementation for MVP

4. **Trade-offs:**
   - **Pros**: Fast, works offline, simple implementation
   - **Cons**: Loads all filtered data into memory (could be issue with thousands of expenses)
   - **Future Improvement**: Could implement offset-based pagination or virtual scrolling for better performance with large datasets

5. **Performance Considerations:**
   - Current implementation is efficient for typical use cases (< 1000 expenses)
   - Filtering happens in-memory after loading from Hive
   - For larger datasets, consider:
     - Indexing by date in Hive
     - Lazy loading with streams
     - Virtual scrolling widgets

## Tech Stack

### Flutter SDK
- **Version**: 3.8.1+
- **Platform Support**: iOS, Android, Web, macOS, Linux, Windows

### Key Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_bloc` | ^9.0.0 | State management |
| `hive` | ^2.2.3 | Local NoSQL database |
| `hive_flutter` | ^1.1.0 | Flutter integration for Hive |
| `equatable` | ^2.0.7 | Value equality for models |
| `http` | ^1.2.2 | HTTP client for API calls |
| `intl` | ^0.19.0 | Internationalization and formatting |
| `file_picker` | ^8.1.2 | File selection from device |
| `image_picker` | ^1.1.2 | Image selection from camera/gallery |
| `path_provider` | ^2.1.5 | File system paths |
| `uuid` | ^4.5.1 | Unique ID generation |
| `pdf` | ^3.11.1 | PDF generation |
| `share_plus` | ^10.1.2 | File sharing |
| `csv` | ^6.0.0 | CSV generation |
| `package_info_plus` | ^8.1.1 | App package information |
| `cross_file` | ^0.3.4 | Cross-platform file handling |

### External Services

- **ExchangeRate API**: https://api.exchangerate-api.com/v4
  - Provides real-time currency exchange rates
  - Free tier available
  - No API key required for basic usage

### Development Dependencies

- `flutter_lints`: ^5.0.0 - Linting rules
- `build_runner`: ^2.4.11 - Code generation
- `hive_generator`: ^2.0.1 - Hive adapter generation
- `bloc_test`: ^10.0.0 - BLoC testing utilities
- `mocktail`: ^1.0.4 - Mocking for tests
- `hive_test`: ^1.0.1 - Hive testing utilities

## Getting Started

### Prerequisites

- Flutter SDK 3.8.1 or higher
- Dart SDK (comes with Flutter)
- Android Studio / Xcode (for mobile development)
- VS Code or Android Studio (recommended IDEs)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd expences_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (for Hive adapters)**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

### Running the App

1. **Check Flutter setup**
   ```bash
   flutter doctor
   ```

2. **Run on connected device/emulator**
   ```bash
   flutter run
   ```

3. **Run on specific platform**
   ```bash
   flutter run -d <device-id>  # List devices with: flutter devices
   ```

### Platform-Specific Setup

#### iOS
- Requires Xcode installed
- Run `pod install` in `ios/` directory (if needed)
- Minimum iOS version: 12.0

#### Android
- Requires Android Studio
- Minimum Android SDK: 21 (Android 5.0)
- Target Android SDK: 33+

#### Web
- Run with: `flutter run -d chrome`
- Some features (camera, file picker) may have limitations on web

## Usage Guide

### Adding an Expense or Income

1. Tap the **+** button in the bottom navigation bar
2. Select **Expense** or **Income** type
3. Enter the amount in the amount field
4. Select currency from the currency dropdown
5. Choose a category (or create a new one)
6. Select a date (defaults to today)
7. Optionally add notes
8. Optionally attach a receipt:
   - Tap "Attach Receipt"
   - Choose: Take photo, Choose from gallery, or Choose file
9. Tap **Save** to store the transaction

The app automatically converts the amount to USD using current exchange rates.

### Managing Categories

**Using Default Categories:**
- 7 default categories are available: Groceries, Entertainment, Transport, Rent, Shopping, Gas, Bills

**Creating Custom Categories:**
1. While adding an expense, tap the category field
2. Scroll to the bottom and tap **+ Add Category**
3. Enter category name
4. Select an icon from the icon picker
5. Tap **Save**

Custom categories are saved and available for future use.

### Filtering Expenses

**On Dashboard:**
1. Tap the filter button (calendar icon) in the header
2. Select a preset:
   - **This Month** (default)
   - **Last 7 Days**
3. Or select **Custom Range** to choose specific dates
4. Tap **Apply**

**On Expenses List:**
- Same filtering options available
- Filter persists when navigating between screens

### Viewing Expenses

**Dashboard:**
- Shows recent 5 expenses
- Tap "See all" to view complete list

**Expenses List:**
- Paginated view (10 items per page)
- Scroll to bottom to load more
- Pull down to refresh
- Each expense shows: category icon, amount, currency, date, and notes

### Exporting Data

1. Navigate to **Profile** tab
2. Scroll to **Export Data** section
3. Choose export format:
   - **Export to CSV**: Creates a CSV file with all expense data
   - **Export to PDF**: Creates a PDF with statistics and expense list
4. Wait for export to complete
5. Tap **Share File** to share via your device's sharing options

**CSV Export Includes:**
- Date, Type, Category, Amount (Original), Currency, Amount (USD), Notes

**PDF Export Includes:**
- Summary statistics (total income, expenses, balance, transaction count)
- Complete expense list with all details
- Formatted for easy reading

### Attaching Receipts

1. While adding/editing an expense, scroll to **Attach Receipt** section
2. Tap the receipt field
3. Choose source:
   - **Take photo**: Opens camera to capture receipt
   - **Choose from gallery**: Select existing image from gallery
   - **Choose file**: Select file from device storage
4. Receipt is automatically saved and linked to the expense
5. To remove: Tap the remove button on the receipt preview

## Project Structure

### Key Directories

**`lib/src/core/`**
- Shared constants, styles, and utilities
- Design system components
- Theme configuration

**`lib/src/data/`**
- Data models with Hive adapters
- Repository implementations
- External service integrations
- Data source configurations

**`lib/src/features/`**
- Feature modules, each containing:
  - `bloc/`: State management (events, states, bloc)
  - `view/`: UI pages and screens
  - `widgets/`: Feature-specific widgets (if any)

**`test/`**
- Unit tests for repositories
- Widget tests
- Test helpers and mocks

### Key Files

- `lib/main.dart`: Application entry point
- `lib/src/bootstrap.dart`: Initialization and Hive setup
- `lib/src/app/app.dart`: Main app widget with providers
- `lib/src/features/shell/view/shell_page.dart`: Main navigation shell

## Data Models

### Expense Model

```dart
class Expense {
  String id;                    // Unique identifier
  String categoryId;            // Reference to category
  double amount;                // Original amount in currencyCode
  String currencyCode;          // Currency (e.g., "USD", "EUR")
  double usdAmount;             // Amount converted to USD
  DateTime date;                // Transaction date
  String? receiptPath;          // Path to attached receipt
  String? notes;                // Optional notes
  ExpenseKind kind;             // expense or income
  DateTime createdAt;           // Creation timestamp
  DateTime updatedAt;           // Last update timestamp
}
```

### Category Model

```dart
class Category {
  String id;                    // Unique identifier
  String name;                  // Display name
  String iconName;              // Icon identifier
  bool isCustom;                // Whether user-created
  int? colorHex;                // Optional color
}
```

### Currency Conversion

- Exchange rates fetched from ExchangeRate API
- Rates cached in local Hive database
- Conversion happens automatically when saving expenses
- All expenses stored with both original amount and USD equivalent

### Default Categories

1. **Groceries** - Shopping cart icon
2. **Entertainment** - Theater icon
3. **Transport** - Car icon
4. **Rent** - Home icon
5. **Shopping** - Shopping bag icon
6. **Gas** - Gas station icon
7. **Bills** - Receipt icon

## Trade-offs and Assumptions

### Design Decisions

1. **Local-Only Storage**
   - **Decision**: All data stored locally using Hive, no cloud sync
   - **Trade-off**: Users can't access data across devices, but ensures privacy and works offline
   - **Assumption**: Single-device usage is acceptable for MVP

2. **Currency Rate Caching**
   - **Decision**: Exchange rates cached indefinitely, no expiration
   - **Trade-off**: Rates may become stale, but app works offline
   - **Assumption**: Users don't need real-time rates for historical expenses

3. **In-Memory Pagination**
   - **Decision**: Load all filtered expenses into memory for pagination
   - **Trade-off**: Simple implementation but could be slow with thousands of expenses
   - **Assumption**: Typical users have < 1000 expenses

4. **No Receipt Management UI**
   - **Decision**: Receipts attached to expenses but no dedicated receipts gallery
   - **Trade-off**: Simpler UI, but harder to browse receipts independently
   - **Assumption**: Users primarily view receipts in context of expenses

5. **ExchangeRate API (Free Tier)**
   - **Decision**: Use free tier API without API key
   - **Trade-off**: Subject to rate limits, but no setup required
   - **Assumption**: Free tier limits sufficient for personal use

6. **BLoC Pattern Over Simpler State Management**
   - **Decision**: Use BLoC instead of Provider or setState
   - **Trade-off**: More boilerplate, but better testability and scalability
   - **Assumption**: App will grow in complexity, justifying the overhead

7. **Feature-Based Architecture**
   - **Decision**: Organize by features rather than layers
   - **Trade-off**: Some code duplication, but better modularity
   - **Assumption**: Features will be developed independently

### Technical Assumptions

- Users have internet connection for initial currency rate fetching
- Device has sufficient storage for receipts and Hive database
- Flutter SDK 3.8.1+ is available
- Users understand basic expense tracking concepts
- No need for multi-user or shared accounts

## Known Bugs and Unimplemented Features

### Unimplemented Features

1. **Insights Tab**
   - Currently shows placeholder page
   - Planned: Charts, spending trends, category breakdowns, monthly/yearly comparisons
   - Status: Not implemented

2. **Receipts Tab**
   - Currently shows placeholder page
   - Planned: Gallery view of all receipts, receipt search, receipt organization
   - Status: Not implemented

3. **Expense Editing**
   - Users can add expenses but cannot edit existing ones
   - Status: Not implemented (only create and delete supported)

4. **Expense Deletion**
   - Delete functionality exists in repository but no UI exposed
   - Status: Partially implemented (backend ready, UI missing)

5. **Category Management**
   - Can create categories but cannot edit or delete them
   - Status: Partially implemented

6. **Advanced Filtering**
   - Only date range filtering available
   - Missing: Filter by category, filter by amount range, filter by currency
   - Status: Partially implemented

7. **Search Functionality**
   - No search for expenses by notes, category, or amount
   - Status: Not implemented

8. **Data Backup/Restore**
   - No way to backup or restore data
   - Status: Not implemented

9. **Currency Rate Refresh**
   - No manual refresh option for stale exchange rates
   - Status: Not implemented

10. **Receipt Viewing**
    - Receipts can be attached but not viewed in detail
    - Status: Partially implemented

### Known Issues

1. **Exchange Rate Staleness**
   - Cached rates never expire, may show outdated conversion rates
   - Workaround: App will fetch new rate if conversion fails

2. **Large Dataset Performance**
   - Loading all expenses into memory for pagination may be slow with 1000+ expenses
   - Workaround: Use date filters to reduce dataset size

3. **No Error Recovery for API Failures**
   - If ExchangeRate API is down, currency conversion fails completely
   - Workaround: User can try again later

4. **Receipt Storage**
   - Receipts stored in app documents directory, may consume significant storage
   - No cleanup mechanism for orphaned receipts

5. **Platform Limitations**
   - Some features (camera, file picker) have limitations on web platform
   - Status: Expected behavior, not a bug

## Contributing

### Code Style

- Follow Flutter/Dart style guidelines
- Use `flutter analyze` to check code quality
- Follow existing code patterns and architecture

### Testing

- Write unit tests for repositories and business logic
- Use `bloc_test` for BLoC testing
- Use `mocktail` for mocking dependencies
- Run tests with: `flutter test`

### Architecture Guidelines

- Keep features self-contained
- Use BLoC for state management
- Implement repository pattern for data access
- Follow clean architecture principles

## License

This project is available for use as specified in the license file.

---

**Note**: This app requires an internet connection for currency exchange rate updates. Once rates are fetched, they are cached locally for offline use. Receipt attachments and all expense data are stored locally on your device.

