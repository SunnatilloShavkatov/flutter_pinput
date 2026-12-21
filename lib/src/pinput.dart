import 'dart:async' show Timer;
import 'dart:math' show max;
import 'dart:ui' show BoxHeightStyle, BoxWidthStyle;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

part 'models/models.dart';

part 'models/pin_theme.dart';

part 'models/sms_retriever.dart';

part 'pinput_state.dart';

part 'utils/enums.dart';

part 'utils/extensions.dart';

part 'utils/pinput_constants.dart';

part 'utils/pinput_utils_mixin.dart';

part 'widgets/_pin_item.dart';

part 'widgets/_pinput_selection_gesture_detector_builder.dart';

part 'widgets/widgets.dart';

/// Flutter package to create easily customizable Pin code input field, that your designers can't even draw in Figma 🤭
///
/// ## Features:
/// - Animated Decoration Switching
/// - Form validation
/// - SMS Autofill on iOS
/// - SMS Autofill on Android
/// - Standard Cursor
/// - Custom Cursor
/// - Cursor Animation
/// - Copy From Clipboard
/// - Ready For Custom Keyboard
/// - Standard Paste option
/// - Obscuring Character
/// - Obscuring Widget
/// - Haptic Feedback
/// - Close Keyboard After Completion
/// - Beautiful [Examples](https://github.com/SunnatilloShavkatov/flutter_pinput/tree/master/example/lib/demo)
class Pinput extends StatefulWidget {
  /// Creates a PinPut widget
  const new({
    this.length = PinputConstants._defaultLength,
    this.smsRetriever,
    this.listenForMultipleSmsCodes = false,
    this.defaultPinTheme,
    this.focusedPinTheme,
    this.submittedPinTheme,
    this.followingPinTheme,
    this.disabledPinTheme,
    this.errorPinTheme,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.onTap,
    this.onLongPress,
    this.onTapOutside,
    this.onTapUpOutside,
    this.controller,
    this.focusNode,
    this.preFilledWidget,
    this.separatorBuilder,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.pinContentAlignment = Alignment.center,
    this.animationCurve = Curves.easeIn,
    this.animationDuration = PinputConstants._animationDuration,
    this.pinAnimationType = PinAnimationType.scale,
    this.enabled = true,
    this.readOnly = false,
    this.useNativeKeyboard = true,
    this.toolbarEnabled = true,
    this.autofocus = false,
    this.obscureText = false,
    this.showCursor = true,
    this.isCursorAnimationEnabled = true,
    this.enableIMEPersonalizedLearning = false,
    this.enableInteractiveSelection,
    this.enableSuggestions = false,
    this.hapticFeedbackType = HapticFeedbackType.disabled,
    this.closeKeyboardWhenCompleted = true,
    this.keyboardType = TextInputType.number,
    this.textCapitalization = TextCapitalization.none,
    this.slideTransitionBeginOffset,
    this.cursor,
    this.keyboardAppearance,
    this.inputFormatters = const [],
    this.textInputAction,
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.obscuringCharacter = '•',
    this.obscuringWidget,
    this.selectionControls,
    this.restorationId,
    this.onClipboardFound,
    this.onAppPrivateCommand,
    this.mouseCursor,
    this.forceErrorState = false,
    this.showErrorWhenFocused = false,
    this.errorText,
    this.validator,
    this.errorBuilder,
    this.errorTextStyle,
    this.pinputAutovalidateMode = PinputAutovalidateMode.onSubmit,
    this.scrollPadding = const EdgeInsets.all(20),
    this.contextMenuBuilder = _defaultContextMenuBuilder,
    super.key,
  }) : assert(obscuringCharacter.length == 1, 'obscuringCharacter must be a single character'),
       assert(length > 0, 'length must be greater than 0'),
       assert(textInputAction != TextInputAction.newline, 'Pinput is not multiline'),
       _builder = null;

  /// Creates a PinPut widget with custom pin item builder
  /// This gives you full control over the pin item widget
  new builder({
    required PinItemWidgetBuilder builder,
    this.smsRetriever,
    this.listenForMultipleSmsCodes = false,
    this.length = PinputConstants._defaultLength,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.onTap,
    this.onLongPress,
    this.onTapOutside,
    this.onTapUpOutside,
    this.controller,
    this.focusNode,
    this.separatorBuilder,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.enabled = true,
    this.readOnly = false,
    this.useNativeKeyboard = true,
    this.toolbarEnabled = true,
    this.autofocus = false,
    this.enableIMEPersonalizedLearning = false,
    this.enableInteractiveSelection = false,
    this.enableSuggestions = false,
    this.hapticFeedbackType = HapticFeedbackType.disabled,
    this.closeKeyboardWhenCompleted = true,
    this.keyboardType = TextInputType.number,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardAppearance,
    this.inputFormatters = const [],
    this.textInputAction,
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.selectionControls,
    this.restorationId,
    this.onClipboardFound,
    this.onAppPrivateCommand,
    this.mouseCursor,
    this.forceErrorState = false,
    this.showErrorWhenFocused = false,
    this.validator,
    this.pinputAutovalidateMode = PinputAutovalidateMode.onSubmit,
    this.scrollPadding = const EdgeInsets.all(20),
    this.contextMenuBuilder = _defaultContextMenuBuilder,
    super.key,
  }) : assert(length > 0, 'length must be greater than 0'),
       assert(textInputAction != TextInputAction.newline, 'Pinput is not multiline'),
       _builder = _PinItemBuilder(itemBuilder: builder),
       defaultPinTheme = null,
       focusedPinTheme = null,
       submittedPinTheme = null,
       followingPinTheme = null,
       disabledPinTheme = null,
       errorPinTheme = null,
       preFilledWidget = null,
       pinContentAlignment = Alignment.center,
       animationCurve = Curves.easeIn,
       animationDuration = PinputConstants._animationDuration,
       pinAnimationType = PinAnimationType.scale,
       obscureText = false,
       showCursor = false,
       isCursorAnimationEnabled = false,
       slideTransitionBeginOffset = null,
       cursor = null,
       obscuringCharacter = '•',
       obscuringWidget = null,
       errorText = null,
       errorBuilder = null,
       errorTextStyle = null;

  /// Theme of the pin in default state
  final PinTheme? defaultPinTheme;

  /// Theme of the pin in focused state
  final PinTheme? focusedPinTheme;

  /// Theme of the pin in submitted state
  final PinTheme? submittedPinTheme;

  /// Theme of the pin in following state
  final PinTheme? followingPinTheme;

  /// Theme of the pin in disabled state
  final PinTheme? disabledPinTheme;

  /// Theme of the pin in error state
  final PinTheme? errorPinTheme;

  /// If true keyboard will be closed
  final bool closeKeyboardWhenCompleted;

  /// Displayed fields count. PIN code length.
  final int length;

  /// By default Android autofill is Disabled, you can enable it by passing [smsRetriever]
  /// SmsRetriever exposes methods to listen for incoming SMS and extract code from it
  /// Recommended package to get sms code on Android is smart_auth https://pub.dev/packages/smart_auth
  ///
  /// Pinput owns the retriever: it calls [SmsRetriever.dispose] when Pinput is removed or the retriever is
  /// replaced. Create it once (in `initState`, not in `build`, where every rebuild would restart listening) and
  /// don't share one instance between several Pinputs. To listen again after a code is resent, pass a new
  /// instance or set [listenForMultipleSmsCodes].
  ///
  /// A code is entered only when it has [length] characters, only digits for a number [keyboardType] and
  /// passes [inputFormatters] unchanged.
  final SmsRetriever? smsRetriever;

  /// If true, Pinput calls [SmsRetriever.getSmsCode] again after each received SMS, so a resent code is
  /// entered too. Listening stops when [SmsRetriever.getSmsCode] returns null or throws.
  final bool listenForMultipleSmsCodes;

  /// Fires when user completes pin input
  final ValueChanged<String>? onCompleted;

  /// Called every time input value changes.
  final ValueChanged<String>? onChanged;

  /// See [EditableText.onSubmitted]
  final ValueChanged<String>? onSubmitted;

  /// Called when user clicks on PinPut
  final VoidCallback? onTap;

  /// Triggered when a pointer has remained in contact with the Pinput at the
  /// same location for a long period of time.
  final VoidCallback? onLongPress;

  /// Used to get, modify PinPut value and more.
  /// Don't forget to dispose controller
  /// ``` dart
  ///   @override
  ///   void dispose() {
  ///     controller.dispose();
  ///     super.dispose();
  ///   }
  /// ```
  final TextEditingController? controller;

  /// Defines the keyboard focus for this
  /// To give the keyboard focus to this widget, provide a [focusNode] and then
  /// use the current [FocusScope] to request the focus:
  /// Don't forget to dispose focusNode
  /// ``` dart
  ///   @override
  ///   void dispose() {
  ///     focusNode.dispose();
  ///     super.dispose();
  ///   }
  /// ```
  final FocusNode? focusNode;

  /// Widget that is displayed before field submitted.
  final Widget? preFilledWidget;

  /// Builds a [Pinput] separator
  /// If null SizedBox(width: 8) will be used
  final JustIndexedWidgetBuilder? separatorBuilder;

  /// Builds a [Pinput] item
  /// If null the default _PinItem will be used
  final _PinItemBuilder? _builder;

  /// Defines how [Pinput] fields are being placed inside [Row]
  final MainAxisAlignment mainAxisAlignment;

  /// Defines how [Pinput] and ([errorText] or [errorBuilder]) are being placed inside [Column]
  final CrossAxisAlignment crossAxisAlignment;

  /// Defines how each [Pinput] field are being placed within the container
  final AlignmentGeometry pinContentAlignment;

  /// curve of every [Pinput] Animation
  final Curve animationCurve;

  /// Duration of every [Pinput] Animation
  final Duration animationDuration;

  /// Animation Type of each [Pinput] field
  /// options:
  /// none, scale, fade, slide, rotation
  final PinAnimationType pinAnimationType;

  /// Begin Offset of ever [Pinput] field when [pinAnimationType] is slide
  final Offset? slideTransitionBeginOffset;

  /// Defines [Pinput] state
  final bool enabled;

  /// See [EditableText.readOnly]
  final bool readOnly;

  /// See [EditableText.autofocus]
  final bool autofocus;

  /// Whether to use Native keyboard or custom one
  /// when flag is set to false [Pinput] wont be focusable anymore
  /// so you should set value of [Pinput]'s [TextEditingController] programmatically
  final bool useNativeKeyboard;

  /// If true, paste button will appear on longPress event
  final bool toolbarEnabled;

  /// Whether show cursor or not
  /// Default cursor '|' or [cursor]
  final bool showCursor;

  /// Whether to enable cursor animation
  final bool isCursorAnimationEnabled;

  /// Whether to enable that the IME update personalized data such as typing history and user dictionary data.
  //
  // This flag only affects Android. On iOS, there is no equivalent flag.
  //
  // Defaults to false. Cannot be null.
  final bool enableIMEPersonalizedLearning;

  /// Whether to enable text selection and interactive features like copy/paste.
  /// When enabled, users can select text, use Ctrl+V to paste, and access context menus.
  ///
  /// This is useful for desktop applications where copy/paste is expected behavior.
  /// On mobile, consider using SMS auto-fill or [onClipboardFound] callback instead.
  ///
  /// Defaults to false for security and UX reasons.
  final bool? enableInteractiveSelection;

  /// If [showCursor] true the focused field will show passed Widget
  final Widget? cursor;

  /// The appearance of the keyboard.
  /// This setting is only honored on iOS devices.
  /// If unset, defaults to [ThemeData.brightness].
  final Brightness? keyboardAppearance;

  /// See [EditableText.inputFormatters]
  final List<TextInputFormatter> inputFormatters;

  /// See [EditableText.keyboardType]
  final TextInputType keyboardType;

  /// Provide any symbol to obscure each [Pinput] pin
  /// Recommended ●
  final String obscuringCharacter;

  /// IF [obscureText] is true typed text will be replaced with passed Widget
  final Widget? obscuringWidget;

  /// Whether hide typed pin or not
  final bool obscureText;

  /// See [EditableText.textCapitalization]
  final TextCapitalization textCapitalization;

  /// The type of action button to use for the keyboard.
  ///
  /// Defaults to [TextInputAction.newline] if [keyboardType] is
  /// [TextInputType.multiline] and [TextInputAction.done] otherwise.
  final TextInputAction? textInputAction;

  /// See [EditableText.autofillHints]
  final Iterable<String>? autofillHints;

  /// See [EditableText.enableSuggestions]
  ///
  /// Defaults to false: keyboard suggestions should not show or learn pins and one-time codes.
  final bool enableSuggestions;

  /// See [EditableText.selectionControls]
  final TextSelectionControls? selectionControls;

  /// See [TextField.restorationId]
  ///
  /// Ignored while [obscureText] is true: an obscured pin is never written to the restoration data.
  final String? restorationId;

  /// Fires when the clipboard holds a code this Pinput accepts: [length] characters, digits only for a number
  /// [keyboardType], unchanged by [inputFormatters].
  ///
  /// The clipboard is read when Pinput is created and each time the app resumes, only while Pinput is enabled
  /// and empty. Leave it null to never read the clipboard.
  final ValueChanged<String>? onClipboardFound;

  /// Use haptic feedback everytime user types on keyboard
  /// See more details in [HapticFeedback]
  final HapticFeedbackType hapticFeedbackType;

  /// See [EditableText.onAppPrivateCommand]
  final AppPrivateCommandCallback? onAppPrivateCommand;

  /// See [EditableText.mouseCursor]
  final MouseCursor? mouseCursor;

  /// If true [errorPinTheme] will be applied and [errorText] will be displayed under the Pinput
  final bool forceErrorState;

  /// If true, the error will also be displayed in the focused state. Otherwise the error is not displayed in the focused state.
  final bool showErrorWhenFocused;

  /// Text displayed under the Pinput if Pinput is invalid
  final String? errorText;

  /// Style of error text
  final TextStyle? errorTextStyle;

  /// If [Pinput] has error and [errorBuilder] is passed it will be rendered under the Pinput
  final PinputErrorBuilder? errorBuilder;

  /// Return null if pin is valid or any String otherwise
  final FormFieldValidator<String>? validator;

  /// Return null if pin is valid or any String otherwise
  final PinputAutovalidateMode pinputAutovalidateMode;

  /// When this widget receives focus and is not completely visible (for example scrolled partially
  /// off the screen or overlapped by the keyboard)
  /// then it will attempt to make itself visible by scrolling a surrounding [Scrollable], if one is present.
  /// This value controls how far from the edges of a [Scrollable] the TextField will be positioned after the scroll.
  final EdgeInsets scrollPadding;

  /// {@macro flutter.widgets.EditableText.contextMenuBuilder}
  ///
  /// If not provided, will build a default menu based on the platform.
  ///
  /// See also:
  ///
  ///  * [AdaptiveTextSelectionToolbar], which is built by default.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// A callback to be invoked when a tap is detected outside of this [TapRegion]
  /// The [PointerDownEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  /// This is useful if you want to un-focus the [Pinput] when user taps outside of it
  final TapRegionCallback? onTapOutside;

  /// Called for each tap up that occurs outside of the [TextFieldTapRegion]
  /// group when the text field is focused.
  ///
  /// This is useful if you want to un-focus the [Pinput] when user taps outside of it,
  /// but not when user scrolls outside of it :
  /// ```dart
  /// onTapOutside: (event) => tapPosition = event.position,
  /// onTapUpOutside: (event) {
  ///   if (event.position == tapPosition) _focusNode.unfocus();
  ///   tapPosition = null;
  /// },
  /// ```
  ///
  /// See also: [EditableText.onTapUpOutside].
  final TapRegionUpCallback? onTapUpOutside;

  static Widget _defaultContextMenuBuilder(BuildContext context, EditableTextState editableTextState) =>
      AdaptiveTextSelectionToolbar.editableText(editableTextState: editableTextState);

  @override
  State<Pinput> createState() => _PinputState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PinTheme>('defaultPinTheme', defaultPinTheme, defaultValue: null))
      ..add(DiagnosticsProperty<PinTheme>('focusedPinTheme', focusedPinTheme, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enableInteractiveSelection', enableInteractiveSelection, defaultValue: null))
      ..add(DiagnosticsProperty<PinTheme>('submittedPinTheme', submittedPinTheme, defaultValue: null))
      ..add(DiagnosticsProperty<PinTheme>('followingPinTheme', followingPinTheme, defaultValue: null))
      ..add(DiagnosticsProperty<PinTheme>('disabledPinTheme', disabledPinTheme, defaultValue: null))
      ..add(DiagnosticsProperty<PinTheme>('errorPinTheme', errorPinTheme, defaultValue: null))
      ..add(DiagnosticsProperty<TextEditingController>('controller', controller, defaultValue: null))
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(DiagnosticsProperty<bool>('listenForMultipleSmsCodes', listenForMultipleSmsCodes, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('closeKeyboardWhenCompleted', closeKeyboardWhenCompleted, defaultValue: true))
      ..add(DiagnosticsProperty<TextInputType>('keyboardType', keyboardType, defaultValue: TextInputType.number))
      ..add(DiagnosticsProperty<int>('length', length, defaultValue: PinputConstants._defaultLength))
      ..add(DiagnosticsProperty<ValueChanged<String>?>('onCompleted', onCompleted, defaultValue: null))
      ..add(DiagnosticsProperty<ValueChanged<String>?>('onChanged', onChanged, defaultValue: null))
      ..add(DiagnosticsProperty<ValueChanged<String>?>('onClipboardFound', onClipboardFound, defaultValue: null))
      ..add(DiagnosticsProperty<VoidCallback?>('onTap', onTap, defaultValue: null))
      ..add(DiagnosticsProperty<VoidCallback?>('onLongPress', onLongPress, defaultValue: null))
      ..add(DiagnosticsProperty<Widget?>('preFilledWidget', preFilledWidget, defaultValue: null))
      ..add(DiagnosticsProperty<Widget?>('cursor', cursor, defaultValue: null))
      ..add(DiagnosticsProperty<JustIndexedWidgetBuilder?>('separatorBuilder', separatorBuilder, defaultValue: null))
      ..add(DiagnosticsProperty<Widget?>('obscuringWidget', obscuringWidget, defaultValue: null))
      ..add(
        DiagnosticsProperty<MainAxisAlignment>(
          'mainAxisAlignment',
          mainAxisAlignment,
          defaultValue: MainAxisAlignment.center,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'pinContentAlignment',
          pinContentAlignment,
          defaultValue: Alignment.center,
        ),
      )
      ..add(DiagnosticsProperty<Curve>('animationCurve', animationCurve, defaultValue: Curves.easeIn))
      ..add(
        DiagnosticsProperty<Duration>(
          'animationDuration',
          animationDuration,
          defaultValue: PinputConstants._animationDuration,
        ),
      )
      ..add(
        DiagnosticsProperty<PinAnimationType>(
          'pinAnimationType',
          pinAnimationType,
          defaultValue: PinAnimationType.scale,
        ),
      )
      ..add(DiagnosticsProperty<Offset?>('slideTransitionBeginOffset', slideTransitionBeginOffset, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('readOnly', readOnly, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('obscureText', obscureText, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false))
      ..add(DiagnosticsProperty<bool>('useNativeKeyboard', useNativeKeyboard, defaultValue: true))
      ..add(DiagnosticsProperty<bool>('toolbarEnabled', toolbarEnabled, defaultValue: true))
      ..add(DiagnosticsProperty<bool>('showCursor', showCursor, defaultValue: true))
      ..add(DiagnosticsProperty<String>('obscuringCharacter', obscuringCharacter, defaultValue: '•'))
      ..add(DiagnosticsProperty<bool>('enableSuggestions', enableSuggestions, defaultValue: false))
      ..add(
        DiagnosticsProperty<List<TextInputFormatter>>(
          'inputFormatters',
          inputFormatters,
          defaultValue: const <TextInputFormatter>[],
        ),
      )
      ..add(EnumProperty<TextInputAction>('textInputAction', textInputAction, defaultValue: null))
      ..add(
        EnumProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.none,
        ),
      )
      ..add(DiagnosticsProperty<Brightness>('keyboardAppearance', keyboardAppearance, defaultValue: null))
      ..add(
        DiagnosticsProperty<Iterable<String>?>(
          'autofillHints',
          autofillHints,
          defaultValue: const [AutofillHints.oneTimeCode],
        ),
      )
      ..add(DiagnosticsProperty<TextSelectionControls?>('selectionControls', selectionControls, defaultValue: null))
      ..add(DiagnosticsProperty<String?>('restorationId', restorationId, defaultValue: null))
      ..add(
        DiagnosticsProperty<AppPrivateCommandCallback?>('onAppPrivateCommand', onAppPrivateCommand, defaultValue: null),
      )
      ..add(DiagnosticsProperty<MouseCursor?>('mouseCursor', mouseCursor, defaultValue: null))
      ..add(DiagnosticsProperty<TextStyle?>('errorTextStyle', errorTextStyle, defaultValue: null))
      ..add(DiagnosticsProperty<PinputErrorBuilder?>('errorBuilder', errorBuilder, defaultValue: null))
      ..add(DiagnosticsProperty<FormFieldValidator<String>?>('validator', validator, defaultValue: null))
      ..add(
        DiagnosticsProperty<PinputAutovalidateMode>(
          'pinputAutovalidateMode',
          pinputAutovalidateMode,
          defaultValue: PinputAutovalidateMode.onSubmit,
        ),
      )
      ..add(
        DiagnosticsProperty<HapticFeedbackType>(
          'hapticFeedbackType',
          hapticFeedbackType,
          defaultValue: HapticFeedbackType.disabled,
        ),
      )
      ..add(
        DiagnosticsProperty<EditableTextContextMenuBuilder?>(
          'contextMenuBuilder',
          contextMenuBuilder,
          defaultValue: _defaultContextMenuBuilder,
        ),
      );
  }
}
