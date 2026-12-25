import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../shared/themes/app_text_style.dart';
import '../models/ticket_model.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge(this.priority, {super.key});

  final TicketPriority priority;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (priority) {
      TicketPriority.urgent => (ColorName.error, Colors.white),
      TicketPriority.high => (ColorName.secondary, ColorName.ink),
      TicketPriority.normal => (ColorName.priorityNormalBg, ColorName.infoText),
      TicketPriority.low => (
        ColorName.priorityLowBg,
        ColorName.priorityLowText,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.label,
        style: ts(13, weight: FontWeight.w700, height: 1.3, color: foreground),
      ),
    );
  }
}
