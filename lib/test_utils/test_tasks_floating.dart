// ignore_for_file: avoid_print

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'test_config.dart';

// =============================================================================
// TEST TASKS FLOATING CHECKLIST
// =============================================================================
//
// A simple, independent, draggable floating test checklist for manual browser testing.
//
// KEY FEATURES:
//  - ✅ No global state (local StatefulWidget only)
//  - ✅ No dependencies (except Flutter SDK)
//  - ✅ Draggable to any screen position
//  - ✅ Numbered task checklist with ✓ (pass) and ✗ (fail) buttons
//  - ✅ Notes input field (type + Enter/Log button)
//  - ✅ Dev-only rendering (kDebugMode)
//  - ✅ Collapse/expand functionality
//  - ✅ Sticky notes field at bottom
//
// TASK LOG FORMAT:
//   [TEST] CHECK [N/T] label -- ISO-timestamp
//   [TEST] FAIL  [N/T] label -- ISO-timestamp
//   [TEST] UNCHECK [N/T] label -- ISO-timestamp
//
// NOTES LOG FORMAT:
//   [TEST] !!!!! NOTE: your text here -- ISO-timestamp
//
// HOW TO READ LOGS:
//   In __out.txt, search "[TEST]" to find all checklist events.
//   Search "!!!!!" to find tester notes.
//
// USAGE:
//   1. Add <TestTasksFloating /> to your main widget tree (usually in MaterialApp.builder)
//   2. Update test steps in lib/testing/test_config.dart
//   3. Run app, drag widget where you want, click buttons to log
//   4. Copy browser console logs to __out.txt for analysis
//
// Only visible in kDebugMode — excluded from release builds automatically.
// =============================================================================

// ─────────────────────────────────────────────────────────────────────────────
// LOG HELPER FUNCTIONS
// ─────────────────────────────────────────────────────────────────────────────

/// Log a task status change to console
void _logTaskChange(int index, TaskStatus status) {
  final ts = DateTime.now().toIso8601String();
  final n = kTestSteps.length;
  final label = kTestSteps[index];

  switch (status) {
    case TaskStatus.ok:
      print('[TEST] CHECK [${index + 1}/$n] $label -- $ts');
    case TaskStatus.fail:
      print('[TEST] FAIL  [${index + 1}/$n] $label -- $ts');
    case TaskStatus.unchecked:
      print('[TEST] UNCHECK [${index + 1}/$n] $label -- $ts');
  }
}

/// Log a note to console with !!!!! prefix
void _logNote(String note) {
  if (note.trim().isEmpty) return;
  final ts = DateTime.now().toIso8601String();
  print('[TEST] !!!!! NOTE: ${note.trim()} -- $ts');
}

// ─────────────────────────────────────────────────────────────────────────────
// TASK ITEM WIDGET
// ─────────────────────────────────────────────────────────────────────────────

/// Single task item with ✓ and ✗ buttons
class _TaskItem extends StatelessWidget {
  final int index;
  final String label;
  final TaskStatus status;
  final void Function(TaskStatus) onMark;

  const _TaskItem({
    required this.index,
    required this.label,
    required this.status,
    required this.onMark,
  });

  @override
  Widget build(BuildContext context) {
    final isOk = status == TaskStatus.ok;
    final isFail = status == TaskStatus.fail;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✓ button — green when ok, grey outline otherwise
          _StatusButton(
            key: ValueKey('check_$index'),
            icon: Icons.check,
            activeColor: Colors.green.shade600,
            isActive: isOk,
            onTap: () => onMark(TaskStatus.ok),
          ),
          const SizedBox(width: 2),
          // ✗ button — red when fail, grey outline otherwise
          _StatusButton(
            key: ValueKey('fail_$index'),
            icon: Icons.close,
            activeColor: Colors.red.shade600,
            isActive: isFail,
            onTap: () => onMark(TaskStatus.fail),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(
                '${index + 1}. $label',
                style: TextStyle(
                  fontSize: 11,
                  color: isOk
                      ? Colors.green.shade700
                      : isFail
                      ? Colors.red.shade700
                      : Colors.grey.shade900,
                  decoration: isOk
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  decorationColor: Colors.green.shade400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STATUS BUTTON WIDGET
// ─────────────────────────────────────────────────────────────────────────────

/// Small icon button for ✓ / ✗ status marking
class _StatusButton extends StatelessWidget {
  final IconData icon;
  final Color activeColor;
  final bool isActive;
  final VoidCallback onTap;

  const _StatusButton({
    super.key,
    required this.icon,
    required this.activeColor,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(3),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: isActive ? activeColor : Colors.transparent,
          border: Border.all(
            color: isActive ? activeColor : Colors.grey.shade400,
            width: 1.2,
          ),
        ),
        child: Icon(
          icon,
          size: 12,
          color: isActive ? Colors.white : Colors.grey.shade400,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTES FIELD WIDGET
// ─────────────────────────────────────────────────────────────────────────────

/// Notes input field — type text and press Enter or Log button to print with !!!!! prefix
class _NotesField extends StatefulWidget {
  const _NotesField();

  @override
  State<_NotesField> createState() => _NotesFieldState();
}

class _NotesFieldState extends State<_NotesField> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();

  void _submit() {
    _logNote(_ctrl.text);
    _ctrl.clear();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.edit_note, size: 14, color: Colors.blueGrey),
        const SizedBox(width: 4),
        Expanded(
          child: TextField(
            controller: _ctrl,
            focusNode: _focusNode,
            style: const TextStyle(fontSize: 11),
            // Selection handles require an Overlay ancestor. This widget lives
            // outside the Router's Navigator, so we disable interactive
            // selection to avoid the "No Overlay widget found" assertion.
            // Typing + Enter/Log still works perfectly for debug purposes.
            enableInteractiveSelection: false,
            decoration: const InputDecoration(
              hintText: 'Note (type + Enter to log)',
              hintStyle: TextStyle(fontSize: 10, color: Colors.grey),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          height: 26,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: _submit,
            child: const Text('Log', style: TextStyle(fontSize: 10)),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FLOATING BODY WIDGET (Main Implementation)
// ─────────────────────────────────────────────────────────────────────────────

/// The draggable floating test checklist widget with local state
class _FloatingBody extends StatefulWidget {
  const _FloatingBody({required this.onDrag});

  final void Function(Offset delta) onDrag;

  @override
  State<_FloatingBody> createState() => _FloatingBodyState();
}

class _FloatingBodyState extends State<_FloatingBody> {
  // Local state - no global dependencies!
  bool _collapsed = false;
  late List<TaskStatus> _taskStatuses;

  @override
  void initState() {
    super.initState();
    // Initialize all tasks as unchecked
    _taskStatuses = List.filled(kTestSteps.length, TaskStatus.unchecked);
  }

  /// Mark task at [index] with [status]. If already that status, toggle to unchecked.
  void _markTask(int index, TaskStatus status) {
    setState(() {
      _taskStatuses[index] = _taskStatuses[index] == status
          ? TaskStatus.unchecked
          : status;
    });
    // Log immediately after state update
    _logTaskChange(index, _taskStatuses[index]);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.85;

    // Enable dragging by calling the onDrag callback from parent
    return GestureDetector(
      onPanUpdate: (details) {
        widget.onDrag(details.delta);
      },
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withValues(alpha: 0.96),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 310, maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header (draggable area) ──────────────────────────────────
              InkWell(
                onTap: () => setState(() => _collapsed = !_collapsed),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade700,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.checklist,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Test Checklist  ✓/✗ per step',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        _collapsed ? Icons.expand_less : Icons.expand_more,
                        color: Colors.white70,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Task list + notes ────────────────────────────────────────
              if (!_collapsed)
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Scrollable task list
                      Flexible(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Legend
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade600,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          size: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Pass',
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 14,
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade600,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Flexible(
                                        child: Text(
                                          'Fail  (click again to un-mark)',
                                          style: TextStyle(
                                            fontSize: 9,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Task list
                                ...List.generate(
                                  kTestSteps.length,
                                  (i) => _TaskItem(
                                    index: i,
                                    label: kTestSteps[i],
                                    status: _taskStatuses[i],
                                    onMark: (status) => _markTask(i, status),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Sticky notes field
                      const Divider(height: 1, thickness: 0.5),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(8, 4, 8, 8),
                        child: _NotesField(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC WIDGET
// ─────────────────────────────────────────────────────────────────────────────

/// A floating debug checklist for manual browser testing.
///
/// This widget is completely independent with no global state or dependencies.
/// Only renders in [kDebugMode]; invisible in release builds.
///
/// Usage:
/// ```dart
/// MaterialApp(
///   builder: (context, child) => Stack(
///     children: [
///       child ?? const SizedBox.shrink(),
///       const TestTasksFloating(),
///     ],
///   ),
/// )
/// ```
class TestTasksFloating extends StatefulWidget {
  const TestTasksFloating({super.key});

  @override
  State<TestTasksFloating> createState() => _TestTasksFloatingState();
}

class _TestTasksFloatingState extends State<TestTasksFloating> {
  Offset _position = const Offset(20, 20); // Start at top-left

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    // IMPORTANT: Do NOT wrap in a fixed SizedBox or nested MaterialApp/Scaffold.
    // A fixed SizedBox absorbs pointer events over its entire area — even the
    // transparent/empty parts — creating a dead zone where the underlying
    // widgets (e.g. InteractiveViewer) cannot receive touch/mouse events.
    // The _FloatingBody Material is already sized to fit its content, so the
    // hit-testable area matches only the visible card.
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: _FloatingBody(
        onDrag: (delta) {
          setState(() {
            final screenSize = MediaQuery.of(context).size;
            final newPosition = _position + delta;
            // Keep within screen bounds (with padding)
            _position = Offset(
              newPosition.dx.clamp(0, screenSize.width - 320),
              newPosition.dy.clamp(0, screenSize.height - 100),
            );
          });
        },
      ),
    );
  }
}
