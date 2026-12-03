import 'package:flutter/material.dart';
import 'accordion_micro.dart';
import 'card_flip_micro.dart';
import 'day_night_toggle_micro.dart';
import 'like_burst_micro.dart';
import 'send_button_micro.dart';
import 'swipe_delete_micro.dart';
import 'toggle_switch_micro.dart';

export 'accordion_micro.dart';
export 'card_flip_micro.dart';
export 'day_night_toggle_micro.dart';
export 'like_burst_micro.dart';
export 'send_button_micro.dart';
export 'swipe_delete_micro.dart';
export 'toggle_switch_micro.dart';

Widget buildMicroInteractionByKey(String widgetKey) {
  switch (widgetKey) {
    case 'toggle_switch':
      return const ToggleSwitchMicro();
    case 'like_burst':
      return const LikeBurstMicro();
    case 'send_button':
      return const SendButtonMicro();
    case 'accordion':
      return const AccordionMicro();
    case 'card_flip':
      return const CardFlipMicro();
    case 'swipe_delete':
      return const SwipeDeleteMicro();
    case 'day_night_toggle':
      return const DayNightToggleMicro();
    default:
      return const ToggleSwitchMicro();
  }
}
