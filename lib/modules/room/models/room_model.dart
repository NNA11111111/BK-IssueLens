import 'package:equatable/equatable.dart';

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

  String get place => 'Khu $block, tầng $floor';

  String get description => '$place, $kind';

  @override
  List<Object?> get props => [code];
}
