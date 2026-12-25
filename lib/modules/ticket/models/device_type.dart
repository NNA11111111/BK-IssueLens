/// Một triệu chứng của thiết bị.
class Symptom {
  const Symptom(this.label, this.issueName, {this.danger});

  /// Chữ trên nút chọn.
  final String label;

  /// Tên lỗi hiện trên phiếu.
  final String issueName;

  /// Khác null: triệu chứng nguy hiểm, phiếu được xếp mức Khẩn.
  final SafetyRisk? danger;
}

/// Loại nguy hiểm, quyết định lời cảnh báo cho người báo.
enum SafetyRisk {
  fire(
    sign: 'Có dấu hiệu cháy',
    afterSend:
        'Có dấu hiệu cháy. Nhớ báo giảng viên hoặc bảo vệ, đừng để ai dùng thiết bị này.',
  ),
  shock(
    sign: 'Có nguy cơ điện giật',
    afterSend:
        'Có nguy cơ điện giật. Nhớ báo giảng viên hoặc bảo vệ, đừng để ai lại gần.',
  );

  const SafetyRisk({required this.sign, required this.afterSend});

  final String sign;
  final String afterSend;
}

/// Sáu nhóm thiết bị trên trang báo lỗi.
enum DeviceType {
  electric(
    label: 'Điện, ổ cắm',
    question: 'Ổ cắm, điện',
    team: 'Điện',
    icon: 'M4 4h16v16H4zM9 10v2M15 10v2M12 15v1.5',
    parts: ['Ổ cắm 3 chấu', 'Băng keo cách điện'],
    symptoms: [
      Symptom('Cháy sém, tóe lửa', 'Ổ cắm cháy sém', danger: SafetyRisk.fire),
      Symptom('Hở dây điện', 'Hở dây điện', danger: SafetyRisk.shock),
      Symptom('Mất điện', 'Mất điện'),
      Symptom('Lỏng, nứt vỏ', 'Ổ cắm lỏng'),
    ],
  ),
  cooling(
    label: 'Điều hòa, quạt',
    question: 'Điều hòa, quạt',
    team: 'Điện lạnh',
    icon:
        'M3 5h18v8H3zM6 10h12M7 17c0 1.5-1 1.5-1 3M12 17c0 1.5-1 1.5-1 3M17 17c0 1.5-1 1.5-1 3',
    parts: ['Lưới lọc', 'Tụ điện'],
    symptoms: [
      Symptom('Không lạnh', 'Điều hòa không lạnh'),
      Symptom('Chảy nước', 'Điều hòa chảy nước'),
      Symptom('Kêu to', 'Điều hòa, quạt kêu to'),
      Symptom('Không bật được', 'Điều hòa, quạt không bật được'),
    ],
  ),
  light(
    label: 'Đèn',
    question: 'Đèn',
    team: 'Điện',
    icon:
        'M9 18h6M10 21h4M8.5 15c-2-1.4-3-3.2-3-5.500a6.500 6.500 0 0 1 13 0c0 2.300-1 4.100-3 5.500z',
    parts: ['Bóng tuýp 1,2 m', 'Chấn lưu'],
    symptoms: [
      Symptom('Không sáng', 'Đèn không sáng'),
      Symptom('Nhấp nháy', 'Đèn nhấp nháy'),
      Symptom('Rơi, lỏng', 'Đèn rơi, lỏng'),
      Symptom('Hỏng công tắc', 'Hỏng công tắc đèn'),
    ],
  ),
  projector(
    label: 'Máy chiếu, mạng',
    question: 'Máy chiếu, mạng',
    team: 'CNTT',
    icon:
        'M3 8h18v9H3zM15 12.500a2.500 2.500 0 1 0 5 0a2.500 2.500 0 1 0-5 0M6 12h5M6 17v2M18 17v2',
    parts: ['Cáp HDMI', 'Dây mạng'],
    symptoms: [
      Symptom('Không lên hình', 'Máy chiếu không lên hình'),
      Symptom('Hình nhòe', 'Máy chiếu bị nhòe'),
      Symptom('Mất mạng', 'Mất mạng'),
      Symptom('Hỏng dây nối', 'Hỏng dây nối máy chiếu'),
    ],
  ),
  water(
    label: 'Nước',
    question: 'Chỗ này',
    // Thiết kế chưa có tổ nào phụ trách nước, phiếu chờ cán bộ chuyển.
    team: null,
    icon: 'M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z',
    parts: ['Vòi nước', 'Băng tan'],
    symptoms: [
      Symptom('Rò gần ổ điện', 'Nước rò gần ổ điện', danger: SafetyRisk.shock),
      Symptom('Dột trần', 'Trần bị dột'),
      Symptom('Hỏng vòi', 'Hỏng vòi nước'),
      Symptom('Tắc, đọng nước', 'Tắc, đọng nước'),
    ],
  ),
  furniture(
    label: 'Bàn ghế, cửa',
    question: 'Bàn ghế, cửa',
    team: 'Nội thất',
    icon: 'M6 3v18M6 13h12M18 13v8M6 5h8v8',
    parts: ['Ốc vít', 'Bản lề'],
    symptoms: [
      Symptom('Gãy, lỏng', 'Bàn ghế gãy, lỏng'),
      Symptom('Nứt kính', 'Nứt kính'),
      Symptom('Kẹt cửa', 'Kẹt cửa'),
      Symptom('Hỏng khóa', 'Hỏng khóa cửa'),
    ],
  );

  const DeviceType({
    required this.label,
    required this.question,
    required this.team,
    required this.icon,
    required this.parts,
    required this.symptoms,
  });

  final String label;

  /// Chủ ngữ của câu hỏi "... đã hết lỗi chưa?".
  final String question;

  /// Tổ kỹ thuật phụ trách.
  final String? team;
  final String icon;

  /// Vật tư hay thay, hiện ở trang đóng phiếu.
  final List<String> parts;
  final List<Symptom> symptoms;

  Symptom? symptom(String? label) {
    for (final s in symptoms) {
      if (s.label == label) return s;
    }
    return null;
  }
}
