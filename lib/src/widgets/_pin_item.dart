part of '../pinput.dart';

class _PinItem extends StatelessWidget {
  const new({required this.state, required this.index});

  final _PinputState state;
  final int index;

  @override
  Widget build(BuildContext context) {
    final pinTheme = _pinTheme(index);

    return Flexible(
      child: AnimatedContainer(
        height: pinTheme.height,
        width: pinTheme.width,
        constraints: pinTheme.constraints,
        padding: pinTheme.padding,
        margin: pinTheme.margin,
        decoration: pinTheme.decoration,
        alignment: state.widget.pinContentAlignment,
        duration: state.widget.animationDuration,
        curve: state.widget.animationCurve,
        child: AnimatedSwitcher(
          switchInCurve: state.widget.animationCurve,
          switchOutCurve: state.widget.animationCurve,
          duration: state.widget.animationDuration,
          transitionBuilder: _getTransition,
          child: _buildFieldContent(index, pinTheme),
        ),
      ),
    );
  }

  PinTheme _pinTheme(int index) => switch (state._getState(index)) {
    PinItemStateType.focused => _pinThemeOrDefault(state.widget.focusedPinTheme),
    PinItemStateType.submitted => _pinThemeOrDefault(state.widget.submittedPinTheme),
    PinItemStateType.following => _pinThemeOrDefault(state.widget.followingPinTheme),
    PinItemStateType.disabled => _pinThemeOrDefault(state.widget.disabledPinTheme),
    PinItemStateType.error => _pinThemeOrDefault(state.widget.errorPinTheme),
    // The deprecated `initial` state, never produced by Pinput.
    _ => _getDefaultPinTheme(),
  };

  PinTheme _getDefaultPinTheme() => state.widget.defaultPinTheme ?? PinputConstants._defaultPinTheme;

  PinTheme _pinThemeOrDefault(PinTheme? theme) => theme ?? _getDefaultPinTheme();

  Widget _buildFieldContent(int index, PinTheme pinTheme) {
    final pinLength = state._currentLength;
    final value = state._charAt(index);
    final key = ValueKey<String>(value);
    final isSubmittedPin = index < pinLength;

    if (isSubmittedPin) {
      if (state.widget.obscureText && state.widget.obscuringWidget != null) {
        return SizedBox(key: key, child: state.widget.obscuringWidget);
      }

      return Text(
        state.widget.obscureText ? state.widget.obscuringCharacter : value,
        key: key,
        style: pinTheme.textStyle,
      );
    }

    final isActiveField = index == pinLength;
    final focused = state._effectiveFocusNode.hasFocus || !state.widget.useNativeKeyboard;
    final shouldShowCursor = state.widget.showCursor && state.isEnabled && isActiveField && focused;

    if (shouldShowCursor) {
      return _buildCursor(pinTheme);
    }

    if (state.widget.preFilledWidget != null) {
      return SizedBox(key: key, child: state.widget.preFilledWidget);
    }

    return Text('', key: key, style: pinTheme.textStyle);
  }

  Widget _buildCursor(PinTheme pinTheme) {
    if (state.widget.isCursorAnimationEnabled) {
      return _PinputAnimatedCursor(textStyle: pinTheme.textStyle, cursor: state.widget.cursor);
    }

    return _PinputCursor(textStyle: pinTheme.textStyle, cursor: state.widget.cursor);
  }

  Widget _getTransition(Widget child, Animation<double> animation) {
    if (child is _PinputAnimatedCursor) {
      return child;
    }

    switch (state.widget.pinAnimationType) {
      case PinAnimationType.none:
        return child;
      case PinAnimationType.fade:
        return FadeTransition(opacity: animation, child: child);
      case PinAnimationType.scale:
        return ScaleTransition(scale: animation, child: child);
      case PinAnimationType.slide:
        return SlideTransition(
          position: Tween<Offset>(
            begin: state.widget.slideTransitionBeginOffset ?? const Offset(0.8, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      case PinAnimationType.rotation:
        return RotationTransition(turns: animation, child: child);
    }
  }
}
