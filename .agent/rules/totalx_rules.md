---
trigger: always_on
---

# Flutter MVVM + Provider Agentic Rules (totalX)

1. **Architecture (Strict MVVM)**:
   - `views/` must NEVER contain business logic or direct API/database calls. Views only read state via `context.watch<T>()` / `Consumer<T>` and trigger actions via `context.read<T>()`.
   - `view_models/` must extend `ChangeNotifier`, hold UI state (`isLoading`, `errorMessage`, lists), and call `repositories/` or `services/`.
   - `data/repositories/` handles data fetching, caching, search, sorting, and pagination.

2. **State Management**:
   - Use `provider` exclusively. Do not mix in Bloc, Riverpod, or `setState` for shared/async state.

3. **Constants & Clean Code**:
   - Never hardcode magic numbers, URLs, colors, or UI strings in widgets or ViewModels. Always place them in `lib/core/constants/`.
   - Never commit API keys (e.g., MSG91 Auth Key) directly; use environment variables or `--dart-define`.

4. **Lazy Loading**:
   - User lists must be fetched in batches (`AppConstants.pageSize`) using a `ScrollController` listener in the View that triggers `UserViewModel.loadMoreUsers()`.

5. **Error Handling**:
   - All `services/` and `repositories/` must throw typed `AppException` subclasses (`NetworkException`, `AuthException`, `ValidationException`, `StorageException`).
   - `view_models/` must catch exceptions via `ErrorHandler.getMessage(e)`, set `errorMessage`, and never crash the app.
   - `views/` must display `errorMessage` via SnackBar or inline error widget with a retry option.

6. **Git Workflow**:
   - Commit incrementally after each feature/module. Never bundle the entire app into a single commit.

7. **Routing (`go_router`)**:
   - All navigation must use `go_router` configured in `lib/core/routes/app_router.dart`.
   - Never use `Navigator.push` / `Navigator.pop` directly in `views/`; use `context.go()` or `context.push()` with defined route paths/names.

8. **Planning & Approval Workflow**:
   - Before implementing any new feature, module, or significant change, always create a clear, detailed implementation plan first.
   - Present the plan to the user and ask for explicit permission/approval each time before starting the implementation phase.

9. **Testing & Verification**:
   - Always write unit/widget test cases for every new widget, screen, ViewModel, or feature you create.
   - Run `flutter test` (and `flutter analyze` where applicable) after each implemented change or feature to verify everything passes without regressions.
