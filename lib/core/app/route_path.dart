/// [Routers] contains the routes path.
/// These can be used to make push screen call via Routers.
class Routers {
  // Path routers
  ///[splashScreen] is the first screen of the app.
  static const splashScreen = '/';

  ///[welcomeScreen] screen route.
  static const welcomeScreen = '/welcome';

  ///[mainScreen] screen route.
  static const mainScreen = '/main';

  ///[homePage] page route.
  static const homePage = 'home';

  ///[profilePage] page route.
  static const profilePage = 'profile';

  ///[settingsScreen] screen route.
  static const settingsScreen = '/settings';

  ///[scanScreen] quét mã QR ở cửa phòng.
  static const scanScreen = '/scan';

  ///[roomScreen] trang phòng.
  static const roomScreen = '/room/:code';

  ///[reportScreen] báo lỗi mới.
  static const reportScreen = '/report/:roomCode';

  ///[captureScreen] chụp chỗ hỏng hoặc chụp sau khi sửa.
  static const captureScreen = '/capture';

  ///[maskScreen] che thêm trong ảnh.
  static const maskScreen = '/mask';

  ///[reportSentScreen] đã gửi phiếu.
  static const reportSentScreen = '/report-sent/:code';

  ///[ticketScreen] theo dõi phiếu, gồm cả trang đã sửa xong.
  static const ticketScreen = '/ticket/:code';

  ///[myTicketsScreen] phiếu của tôi.
  static const myTicketsScreen = '/my-tickets';

  ///[privacyScreen] dữ liệu của bạn.
  static const privacyScreen = '/privacy';

  ///[technicianLoginScreen] kỹ thuật viên đăng nhập.
  static const technicianLoginScreen = '/technician/login';

  ///[jobsScreen] việc của tổ.
  static const jobsScreen = '/technician/jobs';

  ///[jobDetailScreen] chi tiết việc.
  static const jobDetailScreen = '/technician/jobs/:code';

  ///[closeJobScreen] đóng phiếu.
  static const closeJobScreen = '/technician/jobs/:code/close';
}
