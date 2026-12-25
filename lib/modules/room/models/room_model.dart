import 'package:equatable/equatable.dart';

class RoomModel extends Equatable {
  const RoomModel({
    required this.code,
    required this.block,
    required this.floor,
    required this.kind,
  });

  RoomModel.fromJson(Map<String, dynamic> json)
    : code = json['code'] as String,
      block = json['block'] as String,
      floor = json['floor'] as int,
      kind = json['kind'] as String;

  final String code;
  final String block;
  final int floor;
  final String kind;

  String get place => 'Khu $block, tầng $floor';

  String get description => '$place, $kind';

  @override
  List<Object?> get props => [code];
}
