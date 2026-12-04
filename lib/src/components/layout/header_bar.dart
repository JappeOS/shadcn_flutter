import 'dart:async';

import 'package:flutter/gestures.dart' hide kDoubleTapMinTime;
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:shadcn_flutter/shadcn_flutter_extension.dart';
import 'package:yaru_window/yaru_window.dart';

const _kHeaderBarHeroTag = '<shadeui headerbar hero tag>';
const _kDefaultHeaderbarHeight = 35.0;
const _kPopulatedHeaderbarHeight = 45.0;

/// A widget that displays a header bar with window controls.
class HeaderBar extends StatefulWidget implements PreferredSizeWidget {
  /// The title of the headerbar.
  final String? title;

  /// A widget to display before the [title] widget.
  final Widget? leading;

  /// Widgets to display after the [title] widget.
  final List<Widget>? actions;

  /// Whether the actions should be centered.
  final bool centerActions;

  /// Whether the title should be centered.
  final bool? centerTitle;

  /// Whether the border should always be hidden.
  final bool noBorder;

  /// Spacing around the title.
  final double? titleSpacing;

  /// The background color.
  final Color? backgroundColor;

  /// Whether the title bar is visualized as active.
  final bool? isActive;

  /// Whether the title bar shows a close button.
  final bool? isClosable;

  /// Whether the title bar can be dragged.
  final bool? isDraggable;

  /// Whether the title bar shows a maximize button.
  final bool? isMaximizable;

  /// Whether the title bar shows a minimize button.
  final bool? isMinimizable;

  /// Whether the title bar shows a restore button.
  final bool? isRestorable;

  /// Called when the close button is pressed.
  final FutureOr<void> Function(BuildContext)? onClose;

  /// Called when the title bar dragging begins.
  final FutureOr<void> Function(BuildContext, DragDownDetails)? onDragStart;

  /// Called when the title bar dragging ends.
  final FutureOr<void> Function(BuildContext, DragEndDetails)? onDragEnd;

  /// Called when the title bar is dragged to move the window.
  final FutureOr<void> Function(BuildContext, DragUpdateDetails)? onDrag;

  /// Called when the maximize button is pressed or the title bar is
  /// double-clicked while the window is not maximized.
  final FutureOr<void> Function(BuildContext)? onMaximize;

  /// Called when the minimize button is pressed.
  final FutureOr<void> Function(BuildContext)? onMinimize;

  /// Called when the restore button is pressed or the title bar is
  /// double-clicked while the window is maximized.
  final FutureOr<void> Function(BuildContext)? onRestore;

  /// Called when the secondary mouse button is pressed.
  final FutureOr<void> Function(BuildContext)? onShowMenu;

  /// The tag to use for the [Hero] wrapping the window controls.
  ///
  /// By default, a unique tag is used to ensure that the window controls stay
  /// in place during page transitions. If set to `null`, no [Hero] will be used.
  final Object? heroTag;

  @override
  Size get preferredSize => Size(0, (leading == null && actions == null) ? _kDefaultHeaderbarHeight : _kPopulatedHeaderbarHeight);

  /// Creates a [HeaderBar].
  const HeaderBar(
      {super.key,
      this.title,
      this.leading,
      this.actions,
      this.centerActions = false,
      this.centerTitle = true,
      this.noBorder = false,
      this.titleSpacing,
      this.backgroundColor,
      this.isActive,
      this.isClosable,
      this.isDraggable,
      this.isMaximizable,
      this.isMinimizable,
      this.isRestorable,
      this.onClose,
      this.onDragStart,
      this.onDragEnd,
      this.onDrag,
      this.onMaximize,
      this.onMinimize,
      this.onRestore,
      this.onShowMenu,
      this.heroTag = _kHeaderBarHeroTag});

  @override
  _HeaderBarState createState() => _HeaderBarState();
}

class _HeaderBarState extends State<HeaderBar> {
  late final _closeButton = ShadeWindowControl(
    icon: Icons.close_rounded,
    onTap: widget.onClose != null ? () => widget.onClose!(context) : null,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.colorScheme.isLight;

    final states = <WidgetState>{
      if (widget.isActive != false) WidgetState.focused,
    };

    final defaultBackgroundColor = WidgetStateProperty.resolveWith((states) {
      if (!states.contains(WidgetState.focused)) {
        return theme.colorScheme.background;
      }
      return light
          ? theme.colorScheme.background/*.withLuminance(0.5)*/
          : theme.colorScheme.background/*.withLuminance(0.5)*/; // TODO
    });

    final backgroundColor = WidgetStateProperty.resolveAs(widget.backgroundColor, states)
        ?? defaultBackgroundColor.resolve(states);

    final foregroundColor = theme.colorScheme.foreground;

    final titleTextStyle = (theme.typography.medium).copyWith(
      color: foregroundColor,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      overflow: TextOverflow.ellipsis,
    );

    final defaultBorder = BorderSide(
      strokeAlign: BorderSide.strokeAlignOutside,
      color: light
          ? Colors.black.withValues(alpha: 0.1)
          : Colors.white.withValues(alpha: 0.06),
    );

    final border = Border(
      bottom: widget.noBorder || widget.backgroundColor == Colors.transparent
          ? BorderSide.none
          : defaultBorder
    );

    final gestureSettings = MediaQuery.maybeOf(context)?.gestureSettings;

    final hasTrailingWindowControls =
        widget.isMinimizable == true ||
        widget.isRestorable == true ||
        widget.isMaximizable == true ||
        widget.isClosable == true;

    final hasTrailing =
        widget.actions != null ||
        hasTrailingWindowControls;

    final leading = _backdropEffect(widget.leading);

    final middleSpacing = 8 * theme.scaling;

    return TextFieldTapRegion(
      child: RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        gestures: {
          PanGestureRecognizer: GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
            PanGestureRecognizer.new,
            (instance) => instance
              ..gestureSettings = gestureSettings
              ..onDown = ((p0) => widget.onDragStart?.call(context, p0))
              ..onEnd = ((p0) => widget.onDragEnd?.call(context, p0))
              ..onUpdate = ((p0) => widget.onDrag?.call(context, p0)),
          ),
          _PassiveTapGestureRecognizer: GestureRecognizerFactoryWithHandlers<_PassiveTapGestureRecognizer>(
            _PassiveTapGestureRecognizer.new,
            (instance) => instance
              ..onDoubleTap = (() => widget.isMaximizable == true
                  ? widget.onMaximize?.call(context)
                  : widget.isRestorable == true
                      ? widget.onRestore?.call(context)
                      : null)
              ..onSecondaryTap = widget.onShowMenu != null
                  ? () => widget.onShowMenu!(context)
                  : null
              ..gestureSettings = gestureSettings,
          ),
        },
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            border: border,
          ),
          padding: EdgeInsets.symmetric(horizontal: 4 * theme.scaling),
          height: widget.preferredSize.height,
          child: widget.centerActions
              ? NavigationToolbar(
                  leading: leading,
                  middle: _maybeHero(
                    child: _backdropEffect(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: widget.actions ?? const [],
                      ),
                    )!,
                  ),
                  trailing: _maybeHero(
                    child: _backdropEffect(
                      _buildWindowControls(),
                    )!,
                  ),
                  centerMiddle: true,
                  middleSpacing: middleSpacing,
                )
              : NavigationToolbar(
                  leading: leading,
                  middle: widget.title == null
                      ? null
                      : _backdropEffect(
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: widget.titleSpacing ?? 8 * theme.scaling,
                            ),
                            child: Text(
                              widget.title!,
                              style: titleTextStyle,
                              maxLines: 1,
                              textAlign: widget.centerTitle == true
                                  ? TextAlign.center
                                  : TextAlign.start,
                            ),
                          ),
                        ),
                  trailing: !hasTrailing
                      ? null
                      : _maybeHero(
                          child: _backdropEffect(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ...?widget.actions,
                                if (hasTrailingWindowControls) ...[
                                  Gap(8 * theme.scaling),
                                  _buildWindowControls(),
                                ],
                              ],
                            ),
                          )!,
                        ),
                  centerMiddle: widget.centerTitle == true,
                  middleSpacing: middleSpacing,
                ),
        ),
      ),
    );
  }

  Widget? _backdropEffect(Widget? child) {
    if (child == null) return null;
    return AnimatedOpacity(
      opacity: widget.isActive == true ? 1 : 0.75,
      duration: const Duration(milliseconds: 100),
      child: child,
    );
  }

  Widget _maybeHero({required Widget child}) {
    if (widget.heroTag == null || context.findAncestorWidgetOfExactType<Hero>() != null) {
      return child;
    }
    return Hero(
      tag: widget.heroTag!,
      child: child,
    );
  }

  Widget _buildWindowControls() {
    final theme = Theme.of(context);
    final bSpacing = 4.0 * theme.scaling;
    final bPadding = EdgeInsets.symmetric(horizontal: bSpacing);
    return Padding(
      padding: bPadding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: bSpacing,
        children: [
          if (widget.isMinimizable == true)
            ShadeWindowControl(
              icon: Icons.minimize_rounded,
              onTap: widget.onMinimize != null
                  ? () => widget.onMinimize!(context)
                  : null,
            ),
          if (widget.isRestorable == true)
            ShadeWindowControl(
              icon: Icons.fullscreen_exit_rounded,
              onTap: widget.onRestore != null
                  ? () => widget.onRestore!(context)
                  : null,
            ),
          if (widget.isMaximizable == true)
            ShadeWindowControl(
              icon: Icons.crop_square_rounded,
              onTap: widget.onMaximize != null
                  ? () => widget.onMaximize!(context)
                  : null,
            ),
          if (widget.isClosable == true)
            widget.isMaximizable == true
                ? _closeButton
                : ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(6),
                    ),
                    child: _closeButton,
                  ),
        ],
      ),
    );
  }
}

class ShadeWindowControl extends StatelessWidget {
  final IconData icon;
  final Function()? onTap;

  const ShadeWindowControl({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scale = Theme.of(context).scaling;
    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: SizedBox(
        width: 25 * scale,
        height: 25 * scale,
        child: IconButton.secondary(
          onPressed: onTap,
          shape: ButtonShape.circle,
          density: ButtonDensity.compact,
          icon: Icon(icon, /*grade: -1,*/ size: 14 * scale),
        ),
      ),
    );
  }
}

class _PassiveTapGestureRecognizer extends TapGestureRecognizer {
  _PassiveTapGestureRecognizer() {
    onTapUp = (_) {};
    onTapCancel = () {};
  }

  GestureDoubleTapCallback? onDoubleTap;

  PointerDownEvent? _firstTapDown;
  PointerUpEvent? _firstTapUp;

  @protected
  @override
  void handleTapUp({
    required PointerDownEvent down,
    required PointerUpEvent up,
  }) {
    super.handleTapUp(down: down, up: up);
    if (onDoubleTap != null && _firstTapDown != null && _firstTapUp != null && down.buttons == kPrimaryButton) {
      // the time from the first tap down to the second tap down
      final interval = down.timeStamp - _firstTapDown!.timeStamp;
      // the time from the first tap up to the second tap down
      final timeBetween = down.timeStamp - _firstTapUp!.timeStamp;
      // the distance between the first tap down and the first tap up
      final slop = (_firstTapDown!.position - _firstTapUp!.position).distance;
      // the distance between the first tap down and the second tap down
      final secondSlop = (_firstTapDown!.position - down.position).distance;
      if (interval < kDoubleTapTimeout && timeBetween >= kDoubleTapMinTime && slop <= kDoubleTapTouchSlop && secondSlop <= kDoubleTapSlop) {
        invokeCallback<void>('onDoubleTap', onDoubleTap!);
        _firstTapDown = null;
        _firstTapUp = null;
        return;
      }
    }
    _firstTapDown = down;
    _firstTapUp = up;
  }

  @protected
  @override
  void handleTapCancel({
    required PointerDownEvent down,
    PointerCancelEvent? cancel,
    required String reason,
  }) {
    super.handleTapCancel(down: down, cancel: cancel, reason: reason);
    _firstTapDown = null;
    _firstTapUp = null;
  }
}

/// A header bar that integrates with YaruWindow to provide window controls.
class WindowHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title of the headerbar.
  final String? title;

  /// A widget to display before the [title] widget.
  final Widget? leading;

  /// Widgets to display after the [title] widget.
  final List<Widget>? actions;

  /// Whether the actions should be centered.
  final bool centerActions;

  /// Whether the title should be centered.
  final bool? centerTitle;

  /// Whether the border should always be hidden.
  final bool noBorder;

  /// Spacing around the title.
  final double? titleSpacing;

  /// The background color.
  final Color? backgroundColor;

  /// Whether the title bar visualized as active.
  final bool? isActive;

  /// Whether the title bar shows a close button.
  final bool? isClosable;

  /// Whether the title bar can be dragged to move the window.
  final bool? isDraggable;

  /// Whether the title bar shows a maximize button.
  final bool? isMaximizable;

  /// Whether the title bar shows a minimize button.
  final bool? isMinimizable;

  /// Whether the title bar shows a restore button.
  final bool? isRestorable;

  /// Called when the close button is pressed.
  final FutureOr<void> Function(BuildContext)? onClose;

  /// Called when the title bar is dragged to move the window.
  final FutureOr<void> Function(BuildContext)? onDrag;

  /// Called when the maximize button is pressed or the title bar is
  /// double-clicked while the window is not maximized.
  final FutureOr<void> Function(BuildContext)? onMaximize;

  /// Called when the minimize button is pressed.
  final FutureOr<void> Function(BuildContext)? onMinimize;

  /// Called when the restore button is pressed or the title bar is
  /// double-clicked while the window is maximized.
  final FutureOr<void> Function(BuildContext)? onRestore;

  /// Called when the secondary mouse button is pressed.
  final FutureOr<void> Function(BuildContext)? onShowMenu;

  /// The tag to use for the [Hero] wrapping the window controls.
  ///
  /// By default, a unique tag is used to ensure that the window controls stay
  /// in place during page transitions. If set to `null`, no [Hero] will be used.
  final Object? heroTag;

  /// Creates a [WindowHeaderBar].
  const WindowHeaderBar({
    super.key,
    this.leading,
    this.title,
    this.actions,
    this.centerActions = false,
    this.centerTitle,
    this.noBorder = false,
    this.titleSpacing,
    this.backgroundColor,
    this.isActive,
    this.isClosable,
    this.isDraggable,
    this.isMaximizable,
    this.isMinimizable,
    this.isRestorable,
    this.onClose = YaruWindow.close,
    this.onDrag = YaruWindow.drag,
    this.onMaximize = YaruWindow.maximize,
    this.onMinimize = YaruWindow.minimize,
    this.onRestore = YaruWindow.restore,
    this.onShowMenu = YaruWindow.showMenu,
    this.heroTag = _kHeaderBarHeroTag,
  });

  @override
  Size get preferredSize => Size(0, (leading == null && actions == null) ? _kDefaultHeaderbarHeight : _kPopulatedHeaderbarHeight);

  /// Ensures that the window is initialized.
  static Future<YaruWindowInstance> ensureInitialized() {
    _windowStates.clear();
    return YaruWindow.ensureInitialized().then((window) {
      window.hideTitle();
      return window;
    });
  }

  static final _windowStates = <YaruWindowInstance, YaruWindowState>{};

  @override
  Widget build(BuildContext context) {
    final window = YaruWindow.of(context);
    return StreamBuilder<YaruWindowState>(
      stream: window.states(),
      initialData: _windowStates[window],
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          _windowStates[window] = snapshot.data!;
        }
        final state = snapshot.data;
        return HeaderBar(
          leading: leading,
          title: title ?? state?.title ?? '',
          actions: actions,
          centerActions: centerActions,
          centerTitle: centerTitle,
          noBorder: noBorder,
          titleSpacing: titleSpacing,
          backgroundColor: backgroundColor,
          isActive: isActive ?? state?.isActive,
          isClosable: isClosable ?? state?.isClosable,
          isDraggable: isDraggable ?? state?.isMovable,
          isMaximizable: isMaximizable
              ?? (state?.isFullscreen == null || state?.isMaximizable == null
                  ? null
                  : (!state!.isFullscreen! && state.isMaximizable!)),
          isMinimizable: isMinimizable ?? state?.isMinimizable,
          isRestorable: isRestorable ?? state?.isRestorable,
          onClose: onClose,
          onDrag: (bc, _) => onDrag?.call(bc),
          onMaximize: onMaximize,
          onMinimize: onMinimize,
          onRestore: onRestore,
          onShowMenu: onShowMenu,
          heroTag: heroTag,
        );
      },
    );
  }
}