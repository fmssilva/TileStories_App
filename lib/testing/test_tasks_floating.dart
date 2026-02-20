// ignore_for_file: avoid_print

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// =============================================================================
// TEST TASKS FLOATING CHECKLIST
// =============================================================================
//
// A debug-only floating overlay with:
//  - Numbered task checklist (click to log to console)
//  - Notes input field (type + Enter/Log button to log with "!!!!!" prefix)
//
// TASK LOGS FORMAT:
//   [TEST] CHECK [N/T] label -- ISO-timestamp
//   [TEST] UNCHECK [N/T] label -- ISO-timestamp
//
// NOTES LOG FORMAT:
//   [TEST] !!!!! NOTE: your text here -- ISO-timestamp
//
// HOW TO READ LOGS:
//   In __run_log.txt, search "[TEST]" to find all checklist events.
//   Search "!!!!!" to find tester notes.
//   Task check lines act as separators between surrounding app logs.
//
// Only visible in kDebugMode — excluded from release builds automatically.
// =============================================================================

// ─────────────────────────────────────────────────────────────────────────────
// TASK LIST — ITERATION 3: Nav1 tab state — BACK restoration
// ─────────────────────────────────────────────────────────────────────────────
// GOAL: Confirm active tab index is saved on navigate-away and restored on BACK.
// Also confirm no Row overflow error in console (NavTabsRow fix verification).
//
// EXPECTED LOGS AFTER BACK:
//   [NAV] BACK /demo-nav1 ...
//   [HIST] flush idx=N pageState={tab:1}
//   [LM] idx=N RESTORE pageState={tab:1}
//   [NAV1] restored tab=1
// ALSO: NO "RenderFlex overflowed" lines in log.
// ─────────────────────────────────────────────────────────────────────────────

const List<String> _kTestTasks = [
  'STEP 1 - App loads on Home page',
  'STEP 2 - Hamburger > Demo Nav 1',
  'STEP 3 - Click tab 2 (switch to second tab)',
  'STEP 4 - Scroll the page down a bit',
  'STEP 5 - Hamburger > Home',
  'STEP 6 - Press browser BACK button',
  'STEP 7 - VERIFY: tab 2 is still active (not tab 1)',
  'STEP 8 - VERIFY: no overflow yellow stripe in header tabs',
];

// ─────────────────────────────────────────────────────────────────────────────
// Internal task item widget
// ─────────────────────────────────────────────────────────────────────────────

class _TaskItem extends StatefulWidget {
  final int index;
  final String label;

  const _TaskItem({required this.index, required this.label});

  @override
  State<_TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<_TaskItem> {
  bool _checked = false;

  void _toggle() {
    setState(() => _checked = !_checked);
    final ts = DateTime.now().toIso8601String();
    if (_checked) {
      print(
        '[TEST] CHECK [${widget.index + 1}/${_kTestTasks.length}] ${widget.label} -- $ts',
      );
    } else {
      print(
        '[TEST] UNCHECK [${widget.index + 1}/${_kTestTasks.length}] ${widget.label} -- $ts',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggle,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              _checked ? Icons.check_box : Icons.check_box_outline_blank,
              size: 16,
              color: _checked ? Colors.green.shade700 : Colors.grey.shade600,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${widget.index + 1}. ${widget.label}',
                style: TextStyle(
                  fontSize: 11,
                  color: _checked ? Colors.grey.shade500 : Colors.grey.shade900,
                  decoration: _checked
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _NotesField — type a note and press Enter or Log to print it with !!!!! prefix
// ─────────────────────────────────────────────────────────────────────────────

class _NotesField extends StatefulWidget {
  const _NotesField();

  @override
  State<_NotesField> createState() => _NotesFieldState();
}

class _NotesFieldState extends State<_NotesField> {
  final _ctrl = TextEditingController();

  void _submit() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final ts = DateTime.now().toIso8601String();
    print('[TEST] !!!!! NOTE: $text -- $ts');
    _ctrl.clear();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Row(
        children: [
          const Icon(Icons.edit_note, size: 14, color: Colors.blueGrey),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: _ctrl,
              style: const TextStyle(fontSize: 11),
              decoration: const InputDecoration(
                hintText: 'Note (Enter to log)',
                hintStyle: TextStyle(fontSize: 10, color: Colors.grey),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 4,
                  horizontal: 6,
                ),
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
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Floating checklist widget
// ─────────────────────────────────────────────────────────────────────────────

class _FloatingBody extends StatefulWidget {
  const _FloatingBody();

  @override
  State<_FloatingBody> createState() => _FloatingBodyState();
}

class _FloatingBodyState extends State<_FloatingBody> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(10),
      color: Colors.white.withValues(alpha: 0.96),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 290),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──────────────────────────────────────────────────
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
                    const Icon(Icons.checklist, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Test Checklist',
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
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...List.generate(
                      _kTestTasks.length,
                      (i) => _TaskItem(index: i, label: _kTestTasks[i]),
                    ),
                    const Divider(height: 10, thickness: 0.5),
                    const _NotesField(),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Public widget — use this in main.dart
// ─────────────────────────────────────────────────────────────────────────────

/// A floating debug checklist for manual browser testing.
/// Only renders content in [kDebugMode]; invisible in release builds.
class TestTasksFloating extends StatelessWidget {
  const TestTasksFloating({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return const _FloatingBody();
  }
}
