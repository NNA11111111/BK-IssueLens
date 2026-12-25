import 'package:equatable/equatable.dart';

/// Phòng học trong đợt thí điểm.
class RoomModel extends Equatable {
  const RoomModel({
    required this.code,
    required this.block,
    required this.floor,
    this.kind = 'phòng lý thuyết',
  });

  final String code;
  final String block;
  final int floor;
  final String kind;

  /// "Khu E, tầng 2"
  String get place => 'Khu $block, tầng $floor';

  /// "Khu E, tầng 2, phòng lý thuyết"
  String get description => '$place, $kind';

  @override
  List<Object?> get props => [code];
}
