# 🎯 Feedback System Guide - Flutter

**TileStories Feedback Patterns - Material 3 + Custom Widgets**

---

## 🚀 QUICK REFERENCE

| User Action           | Feedback Type              | Duration       | Example                      |
| --------------------- | -------------------------- | -------------- | ---------------------------- |
| **Save/Create**       | SnackBar (success)         | 3s             | "Item saved successfully"    |
| **Delete**            | AlertDialog (confirm)      | Until action   | "Delete this item?"          |
| **Loading (<2s)**     | CircularProgressIndicator  | Immediate      | Spinner only                 |
| **Loading (>2s)**     | LoadingIndicator + message | Until complete | "Loading data..."            |
| **Error (retryable)** | ErrorDisplay + retry       | Until retry    | "Loading failed. Try again"  |
| **Error (fatal)**     | AlertDialog                | Until dismiss  | "Connection lost"            |
| **Empty results**     | EmptyState + action        | Persistent     | "No items found. Add first?" |
| **Form validation**   | Text (inline)              | Immediate      | Red text under field         |
| **Background sync**   | SnackBar (optional)        | 2s             | "Data synced"                |

---

## 🎯 CORE PHILOSOPHY

**Use Material 3 built-ins first, create custom components only for standardization.**

Flutter provides excellent feedback components out-of-the-box. We use them as-is and create minimal wrappers for consistency across the app.

---

## 📋 DECISION TREE

### "I need to show feedback for..."

#### 💾 **Data Operations (CRUD)**
```dart
// ✅ CREATE/SAVE: Immediate success feedback
Future<void> saveItem() async {
  try {
    await ref.read(provider.notifier).save(item);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ref.tr(t(pt: 'Salvo com sucesso!', en: 'Saved successfully!'))),
        backgroundColor: Theme.of(context).colorScheme.primary,
        duration: const Duration(seconds: 3),
      ),
    );
  } catch (e) {
    // Error handling below
  }
}

// ✅ DELETE: Confirmation required
Future<void> deleteItem() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(ref.tr(t(pt: 'Confirmar exclusão', en: 'Confirm deletion'))),
      content: Text(ref.tr(t(pt: 'Esta ação não pode ser desfeita.', en: 'This action cannot be undone.'))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(ref.tr(t(pt: 'Cancelar', en: 'Cancel'))),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(ref.tr(t(pt: 'Excluir', en: 'Delete'))),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    // Perform deletion
  }
}
```

#### ⏳ **Loading States**
```dart
// ✅ SHORT OPERATION (<2s): Simple spinner
ElevatedButton(
  onPressed: isLoading ? null : () => performAction(),
  child: isLoading
    ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      )
    : const Text('Save'),
)

// ✅ LONG OPERATION (>2s): With message
AsyncValueBuilder<Data>(
  value: ref.watch(dataProvider),
  loadingMessage: ref.tr(t(pt: 'Salvando...', en: 'Saving...')),
  data: (data) => DataWidget(data),
)

// ✅ KNOWN PROGRESS: Progress bar
LinearProgressIndicator(
  value: uploadProgress, // 0.0 to 1.0
  backgroundColor: Theme.of(context).colorScheme.surface,
  valueColor: AlwaysStoppedAnimation<Color>(
    Theme.of(context).colorScheme.primary,
  ),
)
```

#### ❌ **Error States**
```dart
// ✅ RETRYABLE ERROR: With retry option
ErrorDisplay(
  message: ref.tr(t(pt: 'Erro ao carregar dados', en: 'Failed to load data')),
  onRetry: () => ref.invalidate(dataProvider),
  retryText: ref.tr(t(pt: 'Tentar novamente', en: 'Try again')),
)

// ✅ FATAL ERROR: Modal dialog
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(ref.tr(t(pt: 'Erro de conexão', en: 'Connection error'))),
    content: Text(ref.tr(t(pt: 'Verifique sua internet e tente novamente.', en: 'Check your connection and try again.'))),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(ref.tr(t(pt: 'OK', en: 'OK'))),
      ),
    ],
  ),
)

// ✅ FORM VALIDATION: Inline text
TextFormField(
  validator: (value) {
    if (value?.isEmpty ?? true) {
      return ref.tr(t(pt: 'Campo obrigatório', en: 'Required field'));
    }
    return null;
  },
)
```

#### 📭 **Empty States**
```dart
// ✅ WITH ACTION: Clear filters, add item, etc.
EmptyState(
  icon: Icons.search_off,
  message: ref.tr(t(pt: 'Nenhum resultado encontrado', en: 'No results found')),
  action: EmptyStateAction(
    label: ref.tr(t(pt: 'Limpar filtros', en: 'Clear filters')),
    onPressed: () => ref.read(filtersProvider.notifier).clear(),
  ),
)

// ✅ NO ACTION: Pure informational
EmptyState(
  icon: Icons.inbox,
  message: ref.tr(t(pt: 'Nenhum item ainda', en: 'No items yet')),
)
```

#### 🔔 **Success Notifications**
```dart
// ✅ IMMEDIATE SUCCESS: Auto-dismiss
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(ref.tr(t(pt: 'Operação realizada!', en: 'Operation completed!'))),
    backgroundColor: Theme.of(context).colorScheme.primary,
    duration: const Duration(seconds: 3),
  ),
)

// ✅ WITH UNDO: User can revert
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(ref.tr(t(pt: 'Item removido', en: 'Item removed'))),
    action: SnackBarAction(
      label: ref.tr(t(pt: 'Desfazer', en: 'Undo')),
      onPressed: () => undoRemoval(),
    ),
    duration: const Duration(seconds: 5),
  ),
)
```

#### 🔄 **Background Operations**
```dart
// ✅ OPTIONAL FEEDBACK: Only if user needs to know
Future<void> syncData() async {
  try {
    await ref.read(syncProvider.notifier).sync();
    // Optional: Show only if sync took >3 seconds
    if (DateTime.now().difference(startTime).inSeconds > 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.tr(t(pt: 'Dados sincronizados', en: 'Data synced'))),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  } catch (e) {
    // Show error if sync failed
  }
}
```

---

## 📦 AVAILABLE COMPONENTS

### lib/components/feedback/

#### 1. LoadingIndicator
**When to use:** Standard loading state with optional message

```dart
LoadingIndicator(
  message: ref.tr(t(pt: 'Carregando...', en: 'Loading...')),
  size: LoadingSize.medium, // small, medium, large
)
```

**Features:**
- Theme-aware spinner color
- Optional message (i18n compatible)
- Multiple sizes
- Centered by default

#### 2. ErrorDisplay
**When to use:** Standard error state with retry functionality

```dart
ErrorDisplay(
  message: ref.tr(t(pt: 'Erro ao carregar', en: 'Error loading data')),
  onRetry: () => ref.invalidate(dataProvider),
  retryText: ref.tr(t(pt: 'Tentar novamente', en: 'Try again')),
  error: error, // Optional: shows error details in debug mode
)
```

**Features:**
- Theme-aware error color
- Retry button (optional)
- Error details (debug mode only)
- i18n message support

#### 3. EmptyState
**When to use:** No data / empty list / no search results

```dart
EmptyState(
  icon: Icons.search_off,
  message: ref.tr(t(pt: 'Nenhum resultado', en: 'No results')),
  action: EmptyStateAction(
    label: ref.tr(t(pt: 'Ver todos', en: 'View all')),
    onPressed: () => ref.read(filterProvider.notifier).clear(),
  ),
)
```

**Features:**
- Custom icon
- i18n message
- Optional action button
- Theme-aware colors

#### 4. AsyncValueBuilder<T>
**When to use:** Automatically handle AsyncValue states from FutureProvider

```dart
AsyncValueBuilder<List<Item>>(
  value: ref.watch(itemsProvider),
  data: (items) => ItemList(items),
  loadingMessage: ref.tr(t(pt: 'Carregando...', en: 'Loading...')),
  errorMessage: (error) => ref.tr(t(pt: 'Erro: $error', en: 'Error: $error')),
  onRetry: () => ref.invalidate(itemsProvider),
  retryText: ref.tr(t(pt: 'Tentar novamente', en: 'Try again')),
  checkEmpty: (items) => items.isEmpty,
  emptyMessage: ref.tr(t(pt: 'Nenhum item', en: 'No items')),
)
```

**Features:**
- Automatic data/loading/error handling
- Optional custom widgets for each state
- Empty state detection
- Retry functionality built-in
- i18n support for all messages

---

## ✅ BEST PRACTICES

### 1. **Timing & Duration**
- **Immediate feedback (<100ms)**: No loading indicator needed
- **Short operations (100ms-2s)**: Simple spinner
- **Long operations (>2s)**: Loading message + progress if possible
- **Success notifications**: 2-3 seconds auto-dismiss
- **Error dialogs**: Stay until user dismisses

### 2. **Error Handling**
- **Network errors**: Always provide retry option
- **Validation errors**: Show inline with red text
- **Fatal errors**: Use modal dialogs
- **Debug info**: Show technical details only in debug mode
- **User messages**: Always translate, never show raw errors

### 3. **Success Feedback**
- **Critical actions**: Always confirm (save, delete, send)
- **Non-critical**: Optional SnackBar
- **With undo**: Extend duration to 5 seconds
- **Background ops**: Only notify if >3 seconds or failed

### 4. **Accessibility**
- **Screen readers**: Use Semantics widgets for custom feedback
- **Color blind**: Don't rely on color alone for error/success
- **Motion sensitivity**: Respect system reduce motion settings
- **Keyboard navigation**: Ensure all interactive feedback is keyboard accessible

### 5. **i18n & Localization**
- **All user text**: Use `ref.tr(t(pt: '...', en: '...'))`
- **Pluralization**: Handle singular/plural forms
- **Context**: Consider formal/informal language variations
- **RTL support**: Test with right-to-left languages

### 6. **Performance**
- **Debounce**: Don't show loading for <100ms operations
- **Caching**: Avoid redundant loading states
- **Memory**: Clean up timers/listeners in dispose
- **Battery**: Minimize animations on low-power mode

---

## 🚫 COMMON MISTAKES

### ❌ **Don't block UI unnecessarily**
```dart
// BAD - Blocks UI for fast operation
showDialog(context: context, builder: (context) =>
  AlertDialog(title: Text('Saving...'), content: CircularProgressIndicator()));

// GOOD - Use inline loading
setState(() => isSaving = true);
// ... perform save
setState(() => isSaving = false);
```

### ❌ **Don't show raw errors**
```dart
// BAD
Text('Error: ${error.toString()}')

// GOOD
ErrorDisplay(
  message: ref.tr(t(pt: 'Erro inesperado', en: 'Unexpected error')),
  onRetry: () => retry(),
)
```

### ❌ **Don't hardcode text**
```dart
// BAD
SnackBar(content: Text('Success!'))

// GOOD
SnackBar(content: Text(ref.tr(t(pt: 'Sucesso!', en: 'Success!'))))
```

### ❌ **Don't forget retry options**
```dart
// BAD - User stuck
if (hasError) return Text('Failed to load');

// GOOD - User can recover
ErrorDisplay(
  message: ref.tr(t(pt: 'Falha ao carregar', en: 'Failed to load')),
  onRetry: () => ref.invalidate(provider),
)
```

### ❌ **Don't overuse modals**
```dart
// BAD - Modal for everything
showDialog(context: context, builder: (context) =>
  AlertDialog(title: Text('Saved!')));

// GOOD - Use SnackBar for non-critical
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('Saved!')),
);
```

---

## 🔧 IMPLEMENTATION PATTERNS

### **Riverpod Async Operations**
```dart
// Provider with loading/error states
@riverpod
class DataNotifier extends _$DataNotifier {
  @override
  Future<List<Data>> build() async {
    return await fetchData();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => fetchData());
  }
}

// Usage with AsyncValueBuilder
AsyncValueBuilder<List<Data>>(
  value: ref.watch(dataNotifierProvider),
  data: (data) => DataList(data),
  loadingMessage: ref.tr(t(pt: 'Atualizando...', en: 'Refreshing...')),
  onRetry: () => ref.read(dataNotifierProvider.notifier).refresh(),
)
```

### **Form Validation with Feedback**
```dart
class MyForm extends StatefulWidget {
  @override
  State<MyForm> createState() => _MyFormState();
}

class _MyFormState extends State<MyForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await submitForm();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.tr(t(pt: 'Enviado!', en: 'Submitted!')))),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.tr(t(pt: 'Erro ao enviar', en: 'Submission failed'))),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            validator: (value) => value?.isEmpty ?? true
              ? ref.tr(t(pt: 'Campo obrigatório', en: 'Required'))
              : null,
          ),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
              ? const CircularProgressIndicator()
              : Text(ref.tr(t(pt: 'Enviar', en: 'Submit'))),
          ),
        ],
      ),
    );
  }
}
```

### **Optimistic Updates**
```dart
Future<void> toggleFavorite() async {
  final previousState = ref.read(favoritesProvider);
  // Optimistic update
  ref.read(favoritesProvider.notifier).toggle(itemId);

  try {
    await api.toggleFavorite(itemId);
  } catch (e) {
    // Revert on error
    ref.read(favoritesProvider.notifier).state = previousState;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ref.tr(t(pt: 'Erro ao atualizar', en: 'Update failed'))),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
```

---

## 🧪 TESTING FEEDBACK

### **Unit Tests**
```dart
test('shows loading indicator during async operation', () async {
  when(mockProvider.fetch()).thenAnswer((_) async => Future.delayed(Duration(seconds: 1)));

  await tester.pumpWidget(MyWidget());
  await tester.tap(find.byType(ElevatedButton));
  await tester.pump();

  expect(find.byType(CircularProgressIndicator), findsOneWidget);
});

test('shows error display on failure', () async {
  when(mockProvider.fetch()).thenThrow(Exception('Network error'));

  await tester.pumpWidget(MyWidget());
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();

  expect(find.byType(ErrorDisplay), findsOneWidget);
  expect(find.text('Loading error'), findsOneWidget);
});
```

### **Integration Tests**
```dart
testWidgets('complete save flow with feedback', (tester) async {
  await tester.pumpWidget(MyApp());

  // Fill form
  await tester.enterText(find.byType(TextFormField), 'Test data');
  await tester.tap(find.byType(ElevatedButton));

  // Should show loading
  await tester.pump();
  expect(find.byType(CircularProgressIndicator), findsOneWidget);

  // Should show success
  await tester.pumpAndSettle();
  expect(find.text('Saved successfully!'), findsOneWidget);
});
```

---

**Remember:** Good feedback is invisible when things work, helpful when they don't. Keep it simple, consistent, and user-focused. 🎯

---

## 📦 AVAILABLE COMPONENTS

### lib/components/feedback/

#### 1. LoadingIndicator
**When to use:** Standard loading state with optional message

```dart
LoadingIndicator(
  message: ref.tr(t(pt: 'Carregando POIs...', en: 'Loading POIs...')),
  size: LoadingSize.medium, // small, medium, large
)
```

**Features:**
- Theme-aware spinner color
- Optional message (i18n compatible)
- Multiple sizes
- Centered by default

---

#### 2. ErrorDisplay
**When to use:** Standard error state with retry functionality

```dart
ErrorDisplay(
  message: ref.tr(t(pt: 'Erro ao carregar dados', en: 'Error loading data')),
  onRetry: () => ref.invalidate(dataProvider),
  error: error, // Optional: shows error details in debug mode
)
```

**Features:**
- Theme-aware error color
- Retry button (optional)
- Error details (debug mode only)
- i18n message support

---

#### 3. EmptyState
**When to use:** No data / empty list / no search results

```dart
EmptyState(
  icon: Icons.search_off,
  message: ref.tr(t(pt: 'Nenhum POI encontrado', en: 'No POIs found')),
  action: EmptyStateAction(
    label: ref.tr(t(pt: 'Ver Todos', en: 'View All')),
    onPressed: () => ref.read(filterProvider.notifier).clear(),
  ),
)
```

**Features:**
- Custom icon
- i18n message
- Optional action button
- Theme-aware colors

---

#### 4. AsyncValueBuilder<T>
**When to use:** Automatically handle AsyncValue states from FutureProvider

```dart
final poisAsync = ref.watch(poisProvider);

AsyncValueBuilder<List<POI>>(
  value: poisAsync,
  data: (pois) => POIList(pois),
  // Optional overrides:
  loading: () => CustomLoadingWidget(),
  error: (error, stack) => CustomErrorWidget(error),
  empty: () => EmptyState(...),
)
```

**Features:**
- Automatic data/loading/error handling
- Optional custom widgets for each state
- Empty state detection
- Retry functionality built-in

---

## 🎨 USING MATERIAL 3 BUILT-INS

### SnackBar (Toast-like notifications)
```dart
// Success
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(ref.tr(t(pt: 'Sucesso!', en: 'Success!'))),
    backgroundColor: context.success,
  ),
)

// Error
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(ref.tr(t(pt: 'Erro!', en: 'Error!'))),
    backgroundColor: context.error,
  ),
)

// With action
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Item removed'),
    action: SnackBarAction(
      label: 'Undo',
      onPressed: () {},
    ),
  ),
)
```

### AlertDialog (Modal feedback)
```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(ref.tr(t(pt: 'Confirmar', en: 'Confirm'))),
    content: Text(ref.tr(t(pt: 'Deseja continuar?', en: 'Continue?'))),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(ref.tr(t(pt: 'Cancelar', en: 'Cancel'))),
      ),
      ElevatedButton(
        onPressed: () {
          // Action
          Navigator.pop(context);
        },
        child: Text(ref.tr(t(pt: 'Confirmar', en: 'Confirm'))),
      ),
    ],
  ),
)
```

### CircularProgressIndicator (Spinner)
```dart
// Default
CircularProgressIndicator()

// Themed
CircularProgressIndicator(color: context.primary)

// With size
SizedBox(
  width: 24,
  height: 24,
  child: CircularProgressIndicator(strokeWidth: 2),
)
```

### LinearProgressIndicator (Progress bar)
```dart
// Indeterminate (unknown duration)
LinearProgressIndicator()

// Determinate (known progress)
LinearProgressIndicator(
  value: 0.6, // 60%
  backgroundColor: context.surface,
  valueColor: AlwaysStoppedAnimation<Color>(context.primary),
)
```

---

## 🔄 ASYNC PATTERNS WITH RIVERPOD

### Pattern 1: AsyncValue.when (manual)
```dart
final dataAsync = ref.watch(dataProvider);

dataAsync.when(
  data: (data) => DataWidget(data),
  loading: () => LoadingIndicator(),
  error: (error, stack) => ErrorDisplay(
    message: ref.tr(t(pt: 'Erro', en: 'Error')),
    onRetry: () => ref.invalidate(dataProvider),
  ),
)
```

### Pattern 2: AsyncValueBuilder (automatic)
```dart
final dataAsync = ref.watch(dataProvider);

AsyncValueBuilder<Data>(
  value: dataAsync,
  data: (data) => DataWidget(data),
)
```

### Pattern 3: Inline (simple cases)
```dart
final dataAsync = ref.watch(dataProvider);

if (dataAsync.isLoading) {
  return CircularProgressIndicator();
}

if (dataAsync.hasError) {
  return Text('Error: ${dataAsync.error}');
}

return DataWidget(dataAsync.value!);
```

---

## ✅ BEST PRACTICES

### 1. Loading States
- **Show immediately** on user action
- **Add message** if >2 seconds expected
- **Use CircularProgressIndicator** for unknown duration
- **Use LinearProgressIndicator** for known progress

### 2. Error States
- **Always provide retry** for async operations
- **Show user-friendly message** (i18n)
- **Log technical details** (debug only)
- **Don't show stack traces** to users

### 3. Empty States
- **Explain why empty** (no data vs filtered out)
- **Provide action** to resolve (clear filters, add item)
- **Use friendly icon** and message

### 4. Success Feedback
- **Use SnackBar** for non-critical confirmations
- **Use AlertDialog** for critical actions (delete, etc.)
- **Auto-dismiss** non-critical notifications
- **Keep messages short** and clear

### 5. Consistency
- **Use standard widgets** across app
- **Follow theme colors** (context.primary, context.error, etc.)
- **Translate all messages** (PT/EN with t())
- **Test light/dark themes**

---

## 🚫 COMMON MISTAKES

### ❌ Don't Create Custom Spinners
```dart
// BAD
Widget _myCustomSpinner() {
  return Container(...); // Don't reinvent the wheel
}

// GOOD
CircularProgressIndicator(color: context.primary)
```

### ❌ Don't Show Raw Errors to Users
```dart
// BAD
Text('Error: ${error.toString()}')

// GOOD
ErrorDisplay(
  message: ref.tr(t(pt: 'Erro ao carregar', en: 'Loading error')),
  onRetry: () => ref.invalidate(provider),
)
```

### ❌ Don't Hardcode Messages
```dart
// BAD
SnackBar(content: Text('Success!'))

// GOOD
SnackBar(
  content: Text(ref.tr(t(pt: 'Sucesso!', en: 'Success!'))),
)
```

### ❌ Don't Skip Retry Buttons
```dart
// BAD - User is stuck
if (hasError) return Text('Error occurred');

// GOOD - User can retry
ErrorDisplay(
  message: ref.tr(t(pt: 'Erro', en: 'Error')),
  onRetry: () => ref.invalidate(dataProvider),
)
```

---

## 📊 COMPONENT COMPARISON

| Need         | Material 3 Built-in         | Custom Component    | When to Use                                      |
| ------------ | --------------------------- | ------------------- | ------------------------------------------------ |
| **Spinner**  | `CircularProgressIndicator` | `LoadingIndicator`  | Use built-in for simple, custom for with message |
| **Toast**    | `SnackBar`                  | ❌ None              | Always use SnackBar                              |
| **Modal**    | `AlertDialog`               | ❌ None              | Always use AlertDialog                           |
| **Progress** | `LinearProgressIndicator`   | ❌ None              | Always use built-in                              |
| **Error**    | ❌ Manual                    | `ErrorDisplay`      | Always use custom (retry needed)                 |
| **Empty**    | ❌ Manual                    | `EmptyState`        | Always use custom (consistency)                  |
| **Async**    | `AsyncValue.when`           | `AsyncValueBuilder` | Use builder for consistency                      |

---

## 🎓 EXAMPLES FROM PROJECT

### Current Usage in panorama_page.dart:
```dart
// ✅ GOOD - Standard async pattern
poisAsync.when(
  data: (pois) => _buildPanoramaView(context, ref, pois, showPOIs),
  loading: () => LoadingIndicator(
    message: ref.tr(t(
      pt: 'A carregar pontos de interesse...',
      en: 'Loading points of interest...',
    )),
  ),
  error: (error, stack) => ErrorDisplay(
    message: ref.tr(t(
      pt: 'Erro ao carregar',
      en: 'Loading error',
    )),
    onRetry: () => ref.invalidate(poisProvider),
    error: error,
  ),
)
```

### Improved with AsyncValueBuilder:
```dart
// ✅ EVEN BETTER - Less boilerplate
AsyncValueBuilder<List<POI>>(
  value: ref.watch(poisProvider),
  data: (pois) => _buildPanoramaView(context, ref, pois, showPOIs),
  loadingMessage: t(
    pt: 'A carregar pontos de interesse...',
    en: 'Loading points of interest...',
  ),
)
```

---

**Remember:** Keep it simple, use Material 3, standardize with custom widgets only when needed. 🎯
