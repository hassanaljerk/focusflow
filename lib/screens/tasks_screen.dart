import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../core/app_state.dart';
import '../core/palette.dart';
import '../core/strings.dart';
import '../core/widgets.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _filter = 0;
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (_ctrl.text.trim().isEmpty) return;
    AppScope.read(context).addTask(_ctrl.text);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final p = context.pal;

    List<Task> shown;
    if (_filter == 1) {
      shown = app.tasks.where((t) => !t.done).toList();
    } else if (_filter == 2) {
      shown = app.tasks.where((t) => t.done).toList();
    } else if (_filter == 3) {
      // «المراجعة»: المهام التي حان وقت مراجعتها اليوم، لا المكتملة.
      shown = app.tasks.where(app.hasDueReview).toList();
    } else {
      shown = List<Task>.of(app.tasks);
    }
    final canReorder = _filter == 0;

    return Column(
      children: [
        ScreenTitle(
          s.tasksTitle,
          trailing: IconBtn(
            filled: true,
            label: s.hintTask,
            onTap: _focus.requestFocus,
            child: PhosphorIcon(PhosphorIconsBold.plus, size: 20, color: p.onBrand),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Segmented(
            labels: [s.fAll, s.fActive, s.fDone, s.fReview],
            index: _filter,
            onChanged: (i) => setState(() => _filter = i),
            badges: {3: s.d(app.dueReviews.length)},
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: shown.isEmpty
              ? _Empty(text: _filter == 3 ? s.emptyReviewTasks : s.emptyTasks)
              : ReorderableListView.builder(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 8),
                  buildDefaultDragHandles: false,
                  itemCount: shown.length,
                  onReorder: (o, n) {
                    if (canReorder) app.reorder(o, n);
                  },
                  proxyDecorator: (child, index, animation) =>
                      Material(color: Colors.transparent, child: child),
                  itemBuilder: (context, i) => _row(context, app, s, shown[i], i, canReorder),
                ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 14),
          child: Surface(
            radius: 28,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 6, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focus,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) {
                      _submit();
                      _focus.requestFocus();
                    },
                    style: uiText(p.ink, 16),
                    cursorColor: p.brand,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: s.hintTask,
                      hintStyle: uiText(p.muted, 16),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                Pressable(
                  onTap: _submit,
                  semanticLabel: s.addTask,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: p.brand, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(isRtl(context) ? -1 : 1, 1, 1),
                      child: PhosphorIcon(
                        PhosphorIconsFill.paperPlaneTilt,
                        size: 22,
                        color: p.onBrand,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, AppState app, S s, Task t, int i, bool canReorder) {
    final p = context.pal;
    final titleStyle = uiText(t.done ? p.muted : p.ink, 16, weight: FontWeight.w600).copyWith(
          decoration: t.done ? TextDecoration.lineThrough : TextDecoration.none,
          decorationColor: p.muted,
        );
    return Padding(
      key: ObjectKey(t),
      padding: const EdgeInsets.only(bottom: 10),
      child: Surface(
        radius: 18,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 12),
        child: Row(
          children: [
            Pressable(
              onTap: () => app.toggleDone(t),
              semanticLabel: t.name(s.ar),
              minTarget: true,
              child: CheckDot(on: t.done),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: motion(context, 220),
                    style: titleStyle,
                    child: Text(t.name(s.ar), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      PhosphorIcon(PhosphorIconsRegular.clock, size: 15, color: p.muted),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          s.min(t.minutes),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: uiText(p.muted, 13),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Tag(s.focusTag, p.brand),
                    ],
                  ),
                ],
              ),
            ),
            if (canReorder)
              ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: PhosphorIcon(PhosphorIconsRegular.dotsSixVertical, size: 22, color: p.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(PhosphorIconsDuotone.checkSquare, size: 44, color: p.muted),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: uiText(p.muted, 15, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
