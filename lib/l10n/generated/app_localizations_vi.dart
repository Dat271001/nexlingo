// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get classroomLiveHistory => 'Lịch sử';

  @override
  String get classroomLiveHistoryEmpty =>
      'Chưa có buổi học trực tuyến đã kết thúc.';

  @override
  String get classroomNoUpcomingLiveSessions =>
      'Chưa có buổi học trực tuyến sắp tới.';

  @override
  String get vocabProficient => 'Thành thạo';

  @override
  String get todayPlanReasonRefresh => 'Giữ phong độ kỹ năng';

  @override
  String todayPlanRecall(int percent) {
    return 'Độ nhớ các từ còn $percent%';
  }

  @override
  String get reviewV2Title => 'Ôn tập từ vựng';

  @override
  String get reviewV2Known => 'Tôi biết từ này rồi';

  @override
  String get reviewV2History => 'Lịch sử học từ';

  @override
  String get reviewV2Empty => 'Chưa có từ đến hạn ôn';

  @override
  String get reviewV2Unavailable => 'Bài tập này chưa sẵn sàng';

  @override
  String get reviewV2Expired => 'Phiên ôn tập đã hết hạn';

  @override
  String get reviewV2Missing =>
      'Phiên này không còn khả dụng. Hãy bắt đầu lượt ôn mới.';

  @override
  String get reviewV2Ended =>
      'Phiên đã kết thúc. Hãy kiểm tra kết quả mới nhất.';

  @override
  String get reviewV2Position =>
      'Phiên đã thay đổi. Đang kiểm tra bài hiện tại.';

  @override
  String get reviewV2HintError =>
      'Bài này chưa có gợi ý. Bạn vẫn có thể tiếp tục trả lời.';

  @override
  String get reviewV2AnswerError => 'Hãy kiểm tra câu trả lời và gửi lại.';

  @override
  String get reviewV2AlreadyKnown => 'Từ này đã có trong lịch ôn của bạn.';

  @override
  String get reviewV2Error => 'Chưa thể cập nhật phiên ôn. Hãy thử lại.';

  @override
  String get reviewV2Hint => 'Gợi ý';

  @override
  String get reviewV2HintEffect => 'Dùng gợi ý sẽ giảm XP của câu trả lời này.';

  @override
  String reviewV2FirstLetter(String letter, String lengths) {
    return 'Bắt đầu bằng $letter · độ dài: $lengths';
  }

  @override
  String get reviewV2Submit => 'Kiểm tra';

  @override
  String get reviewV2Continue => 'Tiếp tục';

  @override
  String get reviewV2Finish => 'Xem kết quả';

  @override
  String get reviewV2Answer => 'Câu trả lời của bạn';

  @override
  String get reviewV2Correct => 'Chính xác';

  @override
  String get reviewV2Incorrect => 'Cùng ghi nhớ lại nhé';

  @override
  String reviewV2Expected(String answer) {
    return 'Đáp án: $answer';
  }

  @override
  String reviewV2Progress(int position, int total) {
    return 'Bài $position / $total';
  }

  @override
  String get reviewV2Summary => 'Kết quả ôn tập';

  @override
  String get reviewV2Remembered => 'Đã nhớ';

  @override
  String get reviewV2Forgotten => 'Cần ôn lại';

  @override
  String get reviewV2Unfinished => 'Chưa hoàn tất';

  @override
  String get reviewV2UnfinishedNote =>
      'Các từ chưa hoàn tất vẫn giữ lịch ôn trước đó.';

  @override
  String get reviewV2Xp => 'XP nhận được';

  @override
  String get reviewV2LevelUps => 'Từ tiến bộ';

  @override
  String get reviewV2LevelDowns => 'Từ cần củng cố';

  @override
  String reviewV2Recall(int percent) {
    return 'Độ nhớ: $percent%';
  }

  @override
  String reviewV2NextReview(String date) {
    return 'Lần ôn tiếp: $date';
  }

  @override
  String get reviewV2HistoryEmpty => 'Chưa có lịch sử ôn tập';

  @override
  String get reviewV2Hinted => 'Đã dùng gợi ý';

  @override
  String get reviewV2ListenWord => 'Nghe và chọn từ';

  @override
  String get reviewV2ListenMeaning => 'Nghe và chọn nghĩa';

  @override
  String get reviewV2ImageWord => 'Chọn từ phù hợp với hình';

  @override
  String get reviewV2Ipa => 'Chọn phiên âm';

  @override
  String get reviewV2Match => 'Nối từ với nghĩa';

  @override
  String get reviewV2Scramble => 'Sắp xếp chữ cái';

  @override
  String get reviewV2ClozePick => 'Chọn từ còn thiếu';

  @override
  String get reviewV2Collocation => 'Hoàn thành cụm từ';

  @override
  String get reviewV2Dialogue => 'Hoàn thành hội thoại';

  @override
  String get reviewV2Usage => 'Chọn cách dùng đúng';

  @override
  String get reviewV2Type => 'Nhập từ tiếng Anh';

  @override
  String get reviewV2Dictation => 'Nghe và viết lại';

  @override
  String get reviewV2ClozeType => 'Nhập từ còn thiếu';

  @override
  String get reviewV2Media =>
      'Chưa thể tải nội dung. Hãy thử lại hoặc quay lại sau.';

  @override
  String get reviewV2Listen => 'Nghe';

  @override
  String get reviewV2Done => 'Hoàn tất';

  @override
  String get chatGroup => 'Nhóm';

  @override
  String get chatCreateGroup => 'Tạo nhóm';

  @override
  String get chatGroupName => 'Tên nhóm';

  @override
  String get chatGroupError => 'Kiểm tra tên nhóm và thành viên đã chọn.';

  @override
  String get chatAddMembers => 'Thêm thành viên';

  @override
  String get chatMembers => 'Thành viên nhóm';

  @override
  String get chatAdmin => 'Quản trị viên';

  @override
  String get chatLeave => 'Rời nhóm';

  @override
  String get chatRemoveMember => 'Xóa khỏi nhóm';

  @override
  String get chatRename => 'Đổi tên nhóm';

  @override
  String get chatAvatar => 'Đổi ảnh nhóm';

  @override
  String get chatRemoveAvatar => 'Gỡ ảnh nhóm';

  @override
  String get chatReply => 'Trả lời';

  @override
  String get chatSearch => 'Tìm tin nhắn';

  @override
  String get chatNoResults => 'Không tìm thấy tin nhắn';

  @override
  String get chatMessageMissing => 'Tin nhắn không còn khả dụng';

  @override
  String get chatFile => 'Tài liệu, ảnh, MP3 hoặc MP4';

  @override
  String get chatFileError => 'Không thể mở tệp này.';

  @override
  String get chatRemoveAttachment => 'Bỏ tệp đính kèm';

  @override
  String get chatGroupMinimum => 'Chọn ít nhất hai thành viên';

  @override
  String get chatContext => 'Tin nhắn liên quan';

  @override
  String get chatTitle => 'Tin nhắn';

  @override
  String get aiSharingTitle => 'Chia sẻ dữ liệu với dịch vụ AI';

  @override
  String get aiSharingPrompt => 'Cho phép NexLingo chia sẻ dữ liệu với AI?';

  @override
  String get aiSharingDetails =>
      'Tùy tính năng, NexLingo có thể gửi câu hỏi, nội dung tài liệu bạn chọn, bản ghi âm, bản chép lời và kết quả học tập đến OpenAI, Google Gemini hoặc Microsoft Azure để trả lời, luyện hội thoại và đánh giá phát âm.';

  @override
  String get aiSharingChoice =>
      'Bạn có thể từ chối và vẫn dùng các tính năng khác. Lựa chọn áp dụng cho tài khoản này trên thiết bị này và có thể đổi trong Cài đặt.';

  @override
  String get aiSharingAllow => 'Cho phép';

  @override
  String get aiSharingDecline => 'Không cho phép';

  @override
  String get aiSharingOn => 'Đã cho phép trên thiết bị này';

  @override
  String get aiSharingOff => 'Chưa cho phép trên thiết bị này';

  @override
  String get aiSharingRequired =>
      'Để dùng tính năng này, hãy bật chia sẻ dữ liệu với AI trong Cài đặt.';

  @override
  String get aiSharingSaveError => 'Chưa lưu được lựa chọn. Vui lòng thử lại.';

  @override
  String get chatClearConversation => 'Xóa đoạn chat';

  @override
  String chatClearPrompt(String name) {
    return 'Xóa lịch sử trò chuyện với $name trên tài khoản của bạn? Người khác vẫn xem được tin cũ. Đoạn chat sẽ hiện lại khi có tin nhắn mới.';
  }

  @override
  String get chatClearFailed => 'Chưa thể xóa đoạn chat. Vui lòng thử lại.';

  @override
  String get chatMessageTeacher => 'Nhắn tin với giáo viên';

  @override
  String get chatTeacherAction => 'Nhắn tin cho giáo viên';

  @override
  String get chatContacts => 'Giáo viên';

  @override
  String get chatSubtitle => 'Học tập cùng NexLingo';

  @override
  String get chatEmpty => 'Chưa có cuộc trò chuyện';

  @override
  String get chatEmptyBody =>
      'Chọn giáo viên trong khóa học để bắt đầu trò chuyện.';

  @override
  String get chatNoContacts => 'Chưa có giáo viên có thể nhắn tin.';

  @override
  String get chatComposer => 'Tin nhắn';

  @override
  String get chatSend => 'Gửi tin nhắn';

  @override
  String get chatAttach => 'Đính kèm';

  @override
  String get chatRemoveImage => 'Bỏ ảnh';

  @override
  String get chatImage => 'Hình ảnh';

  @override
  String get chatPreview => 'Xem ảnh';

  @override
  String get chatSending => 'Đang gửi';

  @override
  String get chatSent => 'Đã gửi';

  @override
  String get chatEdit => 'Chỉnh sửa tin nhắn';

  @override
  String get chatEdited => 'Đã chỉnh sửa';

  @override
  String get chatEditInvalid => 'Nhập từ 1 đến 2.000 ký tự.';

  @override
  String get chatDelete => 'Xóa tin nhắn';

  @override
  String get chatDeletePrompt =>
      'Tin nhắn và tệp đính kèm sẽ bị thu hồi với tất cả mọi người. Bạn không thể hoàn tác.';

  @override
  String get chatDeleted => 'Tin nhắn đã được thu hồi';

  @override
  String get chatReport => 'Báo cáo tin nhắn';

  @override
  String get chatReportPrompt =>
      'NexLingo sẽ mở bản nháp email có mã cuộc trò chuyện và mã tin nhắn. Hãy mô tả lý do và nhấn Gửi trong ứng dụng email.';

  @override
  String get chatReportOpen => 'Soạn email';

  @override
  String get chatReportUnavailable =>
      'Không mở được ứng dụng email. Bạn có thể gửi báo cáo đến địa chỉ bên dưới.';

  @override
  String get chatRead => 'Đã đọc';

  @override
  String get chatFailed => 'Chưa gửi được';

  @override
  String get chatUncertain => 'Chưa xác nhận gửi thành công';

  @override
  String get chatNewMessages => 'Tin nhắn mới';

  @override
  String get chatReadOnly =>
      'Cuộc trò chuyện hiện chỉ đọc. Bạn vẫn có thể xem lại các tin nhắn trước.';

  @override
  String get chatPlanRequired =>
      'Nhắn tin cần gói Pro Max và khóa học đủ điều kiện.';

  @override
  String get chatNotAllowed => 'Hiện chưa thể nhắn tin với người này.';

  @override
  String get chatUnavailable => 'Cuộc trò chuyện không khả dụng.';

  @override
  String get chatInvalid =>
      'Nhập tối đa 2.000 ký tự hoặc chọn ảnh, tài liệu, MP3, MP4 tối đa 25 MB.';

  @override
  String get chatRateLimit =>
      'Bạn đang gửi quá nhanh. Vui lòng chờ một chút rồi thử lại.';

  @override
  String get chatConnectionError =>
      'Chưa thể cập nhật tin nhắn. Vui lòng thử lại.';

  @override
  String get chatConnecting => 'Đang kết nối lại…';

  @override
  String get chatNoMessages => 'Bắt đầu cuộc trò chuyện';

  @override
  String get chatLoadEarlier => 'Xem tin nhắn trước';

  @override
  String get chatLoadMore => 'Xem thêm';

  @override
  String get leagueTitle => 'Giải đấu tuần';

  @override
  String get leaguePromotion => 'Vùng lên hạng';

  @override
  String get leagueDemotion => 'Vùng xuống hạng';

  @override
  String get leagueSafe => 'Vùng an toàn';

  @override
  String get leagueUnavailable => 'Giải đấu hiện chưa khả dụng.';

  @override
  String get leagueJoinHint => 'Học và nhận XP để tham gia giải đấu tuần này.';

  @override
  String leagueCohort(int count) {
    return '$count học viên trong nhóm';
  }

  @override
  String leaguePromoteSlots(int count) {
    return '$count suất lên hạng';
  }

  @override
  String leagueDemoteSlots(int count) {
    return '$count suất xuống hạng';
  }

  @override
  String leagueMinimumXp(int count) {
    return 'Tối thiểu $count XP để lên hạng';
  }

  @override
  String get leaderboardNotifications => 'Thông báo xếp hạng';

  @override
  String get leaderboardEnable => 'Bật';

  @override
  String get leaderboardDisable => 'Tắt';

  @override
  String get leaderboardUnranked => 'Chưa có hạng trong kỳ này';

  @override
  String get leaderboardPromoted => 'Bạn đã lên hạng!';

  @override
  String get leaderboardDemoted => 'Xuống hạng';

  @override
  String get leaderboardStayed => 'Giữ hạng';

  @override
  String leaderboardGap(String amount) {
    return 'Còn $amount để vượt hạng phía trên';
  }

  @override
  String get leaderboardResetSoon => 'Còn chưa đầy một giờ';

  @override
  String get leaderboardTitle => 'Bảng xếp hạng';

  @override
  String get leaderboardLeagueTab => 'Giải đấu';

  @override
  String get leaderboardGlobalTab => 'Toàn hệ thống';

  @override
  String get leaderboardMetricLabel => 'Xếp hạng theo';

  @override
  String get leaderboardMetricXp => 'XP';

  @override
  String get leaderboardMetricStudyTime => 'Thời gian học';

  @override
  String get leaderboardPeriodLabel => 'Khoảng thời gian';

  @override
  String get leaderboardPeriodDaily => 'Hôm nay';

  @override
  String get leaderboardPeriodWeekly => 'Tuần này';

  @override
  String get leaderboardPeriodMonthly => 'Tháng này';

  @override
  String get leaderboardPeriodAllTime => 'Mọi thời điểm';

  @override
  String get leaderboardYourRank => 'Hạng của bạn';

  @override
  String leaderboardParticipants(int count) {
    return '$count người tham gia';
  }

  @override
  String get leaderboardTopTitle => 'Dẫn đầu';

  @override
  String get leaderboardAroundTitle => 'Xung quanh bạn';

  @override
  String get leaderboardPreviousWeek => 'Kết quả tuần trước';

  @override
  String get leagueResultTitle => 'Kết quả giải đấu';

  @override
  String get leagueNoResultYet => 'Bạn chưa có kết quả giải đấu tuần.';

  @override
  String get leaderboardVisibilityLabel => 'Cho phép hiển thị thứ hạng của tôi';

  @override
  String get leaderboardHiddenTitle => 'Bạn đang ẩn khỏi bảng xếp hạng';

  @override
  String get leaderboardHiddenBody =>
      'Bật hiển thị trong cài đặt để tham gia và xem thứ hạng.';

  @override
  String get leaderboardNotParticipatingTitle => 'Chưa tham gia giải đấu';

  @override
  String get leaderboardNoResults => 'Chưa có dữ liệu xếp hạng';

  @override
  String get leaderboardNoResultsBody =>
      'Hãy tiếp tục học để xuất hiện trong bảng xếp hạng.';

  @override
  String get leaderboardLoadError => 'Chưa thể tải bảng xếp hạng.';

  @override
  String get leaderboardRetryBody => 'Kiểm tra kết nối rồi thử lại.';

  @override
  String get leaderboardAnonymous => 'Người học NexLingo';

  @override
  String get leaderboardUnknownTier => 'Giải đấu';

  @override
  String get leaderboardUnknownZone => 'Khu vực';

  @override
  String get leaderboardNoReset => 'Chưa có thời điểm kết thúc';

  @override
  String get leaderboardResetting => 'Đang cập nhật kết quả';

  @override
  String get leaderboardPeriodActive => 'Dữ liệu theo khoảng thời gian đã chọn';

  @override
  String leaderboardResetsIn(int days, int hours) {
    return 'Còn $days ngày $hours giờ';
  }

  @override
  String get leaderboardTierBronze => 'Đồng';

  @override
  String get leaderboardTierSilver => 'Bạc';

  @override
  String get leaderboardTierGold => 'Vàng';

  @override
  String get leaderboardTierSapphire => 'Lam ngọc';

  @override
  String get leaderboardTierDiamond => 'Kim cương';

  @override
  String get roadmapHistoryTitle => 'Lịch sử lộ trình';

  @override
  String get roadmapHistoryDetailTitle => 'Chi tiết lộ trình';

  @override
  String get roadmapHistoryCurrent => 'Hiện tại';

  @override
  String roadmapHistoryCreatedAt(String date) {
    return 'Ngày tạo: $date';
  }

  @override
  String get roadmapHistoryContents => 'Nội dung lộ trình';

  @override
  String roadmapHistoryLevel(String level) {
    return 'Trình độ $level';
  }

  @override
  String get roadmapStageModulesTitle => 'Học phần trong chặng';

  @override
  String roadmapVersionLabel(int version) {
    return 'Lộ trình phiên bản $version';
  }

  @override
  String get roadmapHistoryEmpty => 'Chưa có lịch sử lộ trình.';

  @override
  String get profilePhotoPermissionDenied =>
      'Bạn chưa cho phép truy cập ảnh. Bấm nút đổi ảnh để thử lại.';

  @override
  String get profilePhotoPermissionBlocked =>
      'Chưa có quyền truy cập ảnh. Hãy cho phép NexLingo truy cập ảnh trong Cài đặt của thiết bị, rồi thử lại.';

  @override
  String get profileAvatar => 'Ảnh đại diện';

  @override
  String get profileChangeAvatar => 'Đổi ảnh đại diện';

  @override
  String get profileImageHint =>
      'Chọn ảnh tối đa 5 MB. Lưu thay đổi để áp dụng.';

  @override
  String get profileImageTooLarge => 'Vui lòng chọn ảnh không quá 5 MB.';

  @override
  String get profileImageInvalid =>
      'Tệp này không phải ảnh được hỗ trợ. Vui lòng chọn ảnh khác.';

  @override
  String get profileImageSelectionFailed =>
      'Chưa mở được ảnh. Vui lòng thử lại.';

  @override
  String get profileImagePickerUnavailable =>
      'Chức năng chọn ảnh chưa có trong bản đang cài. Vui lòng cập nhật ứng dụng rồi thử lại.';

  @override
  String get profileEdit => 'Chỉnh sửa thông tin';

  @override
  String get profileSave => 'Lưu thay đổi';

  @override
  String get profileCancel => 'Hủy';

  @override
  String get profilePhone => 'Số điện thoại (không bắt buộc)';

  @override
  String get profilePhoneShort => 'Số điện thoại';

  @override
  String get profileAccountInformation => 'Thông tin tài khoản';

  @override
  String get profileNameRequired => 'Vui lòng nhập họ tên.';

  @override
  String get profileLoadFailed =>
      'Chưa tải được thông tin cá nhân. Vui lòng thử lại.';

  @override
  String get profileSaveFailed =>
      'Chưa lưu được thông tin. Các thay đổi của bạn vẫn được giữ lại.';

  @override
  String get profileSaved => 'Đã cập nhật thông tin cá nhân.';

  @override
  String get profileDiscardTitle => 'Bỏ thay đổi?';

  @override
  String get profileDiscardMessage => 'Các thay đổi của bạn chưa được lưu.';

  @override
  String get profileDiscard => 'Bỏ thay đổi';

  @override
  String get profileKeepEditing => 'Tiếp tục chỉnh sửa';

  @override
  String get ipaScoreNotRated => 'Chưa có phân loại';

  @override
  String get ipaScoreExcellent => 'Xuất sắc';

  @override
  String get ipaScoreGood => 'Tốt';

  @override
  String get ipaScoreFair => 'Trung bình';

  @override
  String get ipaScorePoor => 'Cần cải thiện';

  @override
  String ipaScoreOther(String value) {
    return 'Đánh giá khác: $value';
  }

  @override
  String get ipaErrorNone => 'Không có lỗi phát âm';

  @override
  String get ipaErrorMispronunciation => 'Phát âm chưa đúng';

  @override
  String get ipaErrorOmission => 'Thiếu âm';

  @override
  String get ipaErrorInsertion => 'Thừa âm';

  @override
  String get ipaErrorSubstitution => 'Thay thế âm';

  @override
  String ipaErrorOther(String value) {
    return 'Nhận xét khác: $value';
  }

  @override
  String get goalOtherText =>
      'Chia sẻ thêm về mục tiêu của bạn (không bắt buộc)';

  @override
  String get ipaPracticeSyllableScores => 'Âm tiết';

  @override
  String get ipaExpectedSound => 'Âm cần phát';

  @override
  String get ipaRecognizedSound => 'Âm nhận diện';

  @override
  String get ipaRateLimited =>
      'Hệ thống đánh giá phát âm đang bận. Vui lòng thử lại sau.';

  @override
  String ipaRetryAfter(int seconds) {
    return 'Thử lại sau $seconds giây.';
  }

  @override
  String get finalAssessmentAdjust => 'Điều chỉnh lộ trình mới';

  @override
  String get finalAssessmentDefaults =>
      'Không bắt buộc: để trống để dùng lộ trình được đề xuất.';

  @override
  String get finalAssessmentTarget => 'Mục tiêu CEFR (không bắt buộc)';

  @override
  String get finalAssessmentMinutesRange => 'Nhập từ 5–120 phút mỗi ngày.';

  @override
  String get finalAssessmentSkipped =>
      'Bạn đã bỏ qua bài đánh giá này. Chưa có kết quả mới để so sánh.';

  @override
  String get finalAssessmentPlacementSkipped =>
      'Bạn đã bỏ qua bài đầu vào. Chưa có CEFR ban đầu để so sánh.';

  @override
  String get finalAssessmentNotTested => 'Không được đánh giá trong bài này';

  @override
  String get finalAssessmentLowEvidence =>
      'Ít dữ liệu — cần thêm kết quả luyện tập để đánh giá rõ hơn.';

  @override
  String get authOtpIncorrect =>
      'Mã xác minh chưa đúng. Kiểm tra email và thử lại.';

  @override
  String get authOtpAttemptsExceeded =>
      'Bạn đã nhập sai quá nhiều lần. Hãy yêu cầu mã mới khi có thể.';

  @override
  String get authRegistrationExpired =>
      'Phiên đăng ký đã hết hạn. Vui lòng gửi lại thông tin đăng ký.';

  @override
  String get authEmailExists =>
      'Email này đã được đăng ký. Hãy đăng nhập hoặc đặt lại mật khẩu.';

  @override
  String get authPhoneExists =>
      'Số điện thoại này đã được đăng ký. Vui lòng dùng số khác.';

  @override
  String get finalAssessmentTitle => 'Đánh giá cuối lộ trình';

  @override
  String get finalAssessmentJourney => 'Báo cáo lộ trình';

  @override
  String get finalAssessmentMilestone => 'Bạn đã hoàn thành lộ trình!';

  @override
  String get finalAssessmentIntro =>
      'Nhìn lại những kiến thức bạn tích lũy và khám phá bước tiến tiếp theo.';

  @override
  String get finalAssessmentResumeHint =>
      'Bạn có thể rời đi và tiếp tục sau. Các câu trả lời đã nộp được lưu trong phiên đánh giá.';

  @override
  String get finalAssessmentStart => 'Bắt đầu đánh giá';

  @override
  String get finalAssessmentContinue => 'Tiếp tục đánh giá';

  @override
  String get finalAssessmentLater => 'Để sau';

  @override
  String get finalAssessmentResults => 'Xem kết quả tiến bộ';

  @override
  String get finalAssessmentPending => 'Đang tạo báo cáo lộ trình';

  @override
  String get finalAssessmentPendingBody =>
      'Báo cáo sẽ tự hiển thị khi sẵn sàng.';

  @override
  String get finalAssessmentWaitLonger =>
      'Báo cáo vẫn đang được xử lý. Bạn có thể làm mới hoặc quay lại sau.';

  @override
  String get finalAssessmentGenerate => 'Tạo lộ trình mới';

  @override
  String get finalReportWeeks => 'Số tuần';

  @override
  String get finalReportDays => 'Ngày học';

  @override
  String get finalReportMinutes => 'Phút học';

  @override
  String get finalReportActivities => 'Hoạt động';

  @override
  String get finalReportDetails => 'Chi tiết kỹ năng';

  @override
  String get finalReportTarget => 'Mục tiêu';

  @override
  String get finalReportPractice => 'Điểm luyện tập';

  @override
  String get finalAssessmentGenerating => 'Đang chuẩn bị lộ trình tiếp theo';

  @override
  String get finalAssessmentOpenRoadmap => 'Khám phá lộ trình mới';

  @override
  String get finalAssessmentNotEligible =>
      'Chưa có bài đánh giá phù hợp lúc này. Hãy tiếp tục học theo lộ trình của bạn.';

  @override
  String get finalAssessmentError =>
      'Chưa thể xác nhận trạng thái đánh giá. Vui lòng làm mới và thử lại.';

  @override
  String get finalAssessmentCompletionUncertain =>
      'Bài nộp có thể vẫn đang được xử lý. Hãy làm mới để kiểm tra báo cáo mà không nộp lại.';

  @override
  String get finalAssessmentRefresh => 'Làm mới trạng thái';

  @override
  String get finalAssessmentBefore => 'Trước đây';

  @override
  String get finalAssessmentAfter => 'Hiện tại';

  @override
  String get finalAssessmentSkills => 'Kỹ năng';

  @override
  String get finalAssessmentOverview => 'Tổng quan';

  @override
  String get finalAssessmentStrengths => 'Điểm mạnh';

  @override
  String get finalAssessmentWeaknesses => 'Cần củng cố';

  @override
  String get finalAssessmentFeedback => 'Nhận xét';

  @override
  String get finalAssessmentFocus => 'Trọng tâm tiếp theo';

  @override
  String get finalAssessmentComplete => 'Hoàn tất đánh giá';

  @override
  String get gameSoundMute => 'Tắt âm thanh trò chơi';

  @override
  String gameCorrectStreak(int count) {
    return 'Đúng $count câu liên tiếp!';
  }

  @override
  String get gameSoundUnmute => 'Bật âm thanh trò chơi';

  @override
  String get gameSoundSaveError =>
      'Chưa lưu được cài đặt âm thanh. Vui lòng thử lại.';

  @override
  String get classroomTitle => 'Khóa học của tôi';

  @override
  String get coursesTitle => 'Khóa học';

  @override
  String get coursesLearning => 'Đang học';

  @override
  String get coursesPendingShort => 'Chờ duyệt';

  @override
  String get coursesExploreShort => 'Khám phá';

  @override
  String get coursesRequests => 'Yêu cầu tham gia';

  @override
  String get coursesContinue => 'Tiếp tục học';

  @override
  String get coursesEnded => 'Đã kết thúc';

  @override
  String get coursesIntro => 'Quản lý và học tập các khóa học của bạn';

  @override
  String get coursesSubtitle =>
      'Tham gia, theo dõi và khám phá các khóa học phù hợp.';

  @override
  String coursesRequestedOn(String date) {
    return 'Đã gửi: $date';
  }

  @override
  String get chatProMaxEntry => 'Tìm hiểu nhắn tin Pro Max';

  @override
  String get classroomDetailTitle => 'Chi tiết khóa học';

  @override
  String get classroomSubtitle => 'Khóa học, bài tập và tài liệu';

  @override
  String get classroomEmpty => 'Bạn chưa có khóa học';

  @override
  String get classroomEmptyBody =>
      'Khóa học sẽ xuất hiện khi giáo viên duyệt yêu cầu hoặc thêm bạn vào khóa học.';

  @override
  String get classroomSyllabus => 'Lộ trình khóa học';

  @override
  String get classroomMaterials => 'Tài liệu';

  @override
  String get classroomNoSyllabus => 'Chưa có lộ trình được đăng';

  @override
  String get classroomNoMaterials => 'Chưa có tài liệu được đăng';

  @override
  String get classroomOpen => 'Mở tài liệu';

  @override
  String get classroomTeacher => 'Giáo viên';

  @override
  String get classroomWeek => 'Tuần';

  @override
  String classroomActivityCount(int count) {
    return '$count nội dung';
  }

  @override
  String get classroomLearningContent => 'Nội dung học';

  @override
  String get classroomOpenActivity => 'Mở bài học';

  @override
  String get classroomLoadError => 'Chưa thể tải khóa học. Vui lòng thử lại.';

  @override
  String get classroomAccessLost =>
      'Bạn không còn quyền truy cập khóa học này. Vui lòng liên hệ giáo viên.';

  @override
  String get classroomInactive => 'Khóa học này đã ngừng hoạt động.';

  @override
  String get classroomPlanRequired =>
      'Gói hiện tại chưa đáp ứng yêu cầu của khóa học.';

  @override
  String get classroomMaterialMissing => 'Tài liệu này không còn khả dụng.';

  @override
  String get classroomMaterialUnavailable =>
      'Chưa thể tải tài liệu. Vui lòng thử lại sau.';

  @override
  String get classroomViewerUnavailable =>
      'Định dạng chưa được hỗ trợ hoặc máy chưa có ứng dụng phù hợp để mở tệp.';

  @override
  String get classroomSeeAll => 'Xem tất cả';

  @override
  String get classroomSelectedMaterial => 'Tài liệu được chọn';

  @override
  String get classroomDates => 'Thời gian học';

  @override
  String get classroomRelatedTopics => 'Chủ đề từ vựng';

  @override
  String get classroomAttachment => 'Tài liệu đính kèm';

  @override
  String get classroomMembership => 'Khóa học đang tham gia';

  @override
  String get classroomOtherFile => 'Tệp';

  @override
  String get classroomNotAvailable => 'Khóa học không khả dụng';

  @override
  String get homeCoursePromoTitle => 'Khám phá các khóa học';

  @override
  String get homeCoursePromoSubtitle =>
      'Học cùng giáo viên, luyện tập theo lộ trình và nâng cao kỹ năng mỗi ngày.';

  @override
  String get homeCoursePromoCta => 'Khám phá ngay';

  @override
  String get classroomExploreTab => 'Khám phá khóa học';

  @override
  String get classroomMyCoursesTab => 'Khóa học của tôi';

  @override
  String get classroomRequestsTab => 'Yêu cầu đã gửi';

  @override
  String get classroomExploreEmpty => 'Chưa có khóa học khả dụng';

  @override
  String get classroomExploreEmptyBody =>
      'Các khóa học mới sẽ xuất hiện tại đây.';

  @override
  String get classroomAssignmentComingSoon => 'Sắp mở';

  @override
  String get classroomLiveCancelled => 'Đã hủy';

  @override
  String get classroomLiveNotStarted =>
      'Bạn có thể vào phòng học từ 15 phút trước giờ bắt đầu.';

  @override
  String get dailyGoalOptionsChanged =>
      'Các mức mục tiêu đã được cập nhật. Vui lòng chọn lại mục tiêu XP.';

  @override
  String get classroomUpgradeCta => 'Nâng cấp gói học';

  @override
  String get classroomRequestsEmpty => 'Chưa có yêu cầu đăng ký';

  @override
  String get classroomRequestsEmptyBody =>
      'Các yêu cầu đăng ký khóa học của bạn sẽ hiển thị tại đây.';

  @override
  String get classroomRequestEnroll => 'Đăng ký khóa học';

  @override
  String get classroomRequestWaitlist => 'Đăng ký danh sách chờ';

  @override
  String get classroomRequestCancel => 'Hủy yêu cầu';

  @override
  String get classroomRequestPending => 'Đang chờ duyệt';

  @override
  String get classroomRequestWaitlisted => 'Danh sách chờ';

  @override
  String get classroomRequestApproved => 'Đã duyệt';

  @override
  String get classroomRequestRejected => 'Từ chối';

  @override
  String get classroomRequestCancelled => 'Đã hủy';

  @override
  String get classroomRequestMessageHint =>
      'Lời nhắn gửi giáo viên (tùy chọn, tối đa 500 ký tự)';

  @override
  String get classroomRequestSend => 'Gửi yêu cầu';

  @override
  String get classroomRequestSuccess => 'Đã gửi yêu cầu đăng ký khóa học.';

  @override
  String get classroomRequestCancelSuccess => 'Đã hủy yêu cầu đăng ký.';

  @override
  String classroomSeatsLeft(int count) {
    return '$count chỗ trống';
  }

  @override
  String get classroomFull => 'Đã đủ học viên';

  @override
  String get classroomRoadmapTab => 'Lộ trình khóa học';

  @override
  String get classroomAssignmentsTab => 'Bài tập khóa học';

  @override
  String get classroomLeaderboardTab => 'Bảng xếp hạng';

  @override
  String get classroomReviewsTab => 'Nhận xét từ giáo viên';

  @override
  String get classroomAlumniBanner =>
      'Khóa học đã kết thúc. Bạn đang ở chế độ Xem lại (Cựu học viên).';

  @override
  String get classroomJoinLive => 'Vào phòng học';

  @override
  String get classroomLiveSessions => 'Buổi học trực tuyến';

  @override
  String get classroomNoLiveSessions => 'Chưa có buổi học trực tuyến nào.';

  @override
  String get classroomLiveSessionsRefresh => 'Làm mới lịch học trực tuyến';

  @override
  String get classroomLiveUpcoming => 'Sắp diễn ra';

  @override
  String get classroomLiveOngoing => 'Đang diễn ra';

  @override
  String get classroomLiveEnded => 'Đã kết thúc';

  @override
  String get classroomAttendanceAttended => 'Đã điểm danh';

  @override
  String get classroomAttendanceLate => 'Vào muộn';

  @override
  String classroomStudyMinutes(int minutes) {
    return '$minutes phút học';
  }

  @override
  String get classroomLeaderboardWeek => 'Tuần này';

  @override
  String get classroomLeaderboardCourse => 'Toàn khóa';

  @override
  String get classroomLeaderboardEmpty => 'Chưa có bảng xếp hạng';

  @override
  String get classroomReviewsEmpty => 'Chưa có nhận xét từ giáo viên';

  @override
  String get classroomExtensionRequest => 'Xin gia hạn nộp bài';

  @override
  String get classroomExtensionPending => 'Đang chờ duyệt gia hạn';

  @override
  String get classroomExtensionApproved => 'Đã gia hạn';

  @override
  String get classroomExtensionRejected => 'Từ chối gia hạn';

  @override
  String get classroomExtensionReasonHint => 'Lý do xin gia hạn';

  @override
  String get classroomExtensionSuccess => 'Đã gửi yêu cầu gia hạn.';

  @override
  String get classroomErrorPlanRequired =>
      'Cần gói PREMIUM/MAX hoặc trình độ phù hợp để đăng ký khóa học này.';

  @override
  String get classroomErrorNotEnrolling =>
      'Khóa học hiện chưa mở hoặc đã đóng cổng đăng ký.';

  @override
  String get classroomErrorAlreadyEnrolled =>
      'Bạn đã là học viên của khóa học này.';

  @override
  String get classroomErrorDuplicateRequest =>
      'Bạn đã gửi yêu cầu đăng ký cho khóa học này rồi.';

  @override
  String get classroomErrorRequestNotFound => 'Không tìm thấy yêu cầu đăng ký.';

  @override
  String get classroomErrorRequestProcessed => 'Yêu cầu này đã được xử lý.';

  @override
  String get classroomErrorCourseEnded =>
      'Khóa học đã kết thúc, không thể thực hiện thao tác này.';

  @override
  String get classroomErrorLiveUnavailable =>
      'Buổi học trực tuyến chưa sẵn sàng hoặc không có đường dẫn phòng học.';

  @override
  String get authCheckEmailTitle => 'Kiểm tra email của bạn';

  @override
  String get authCheckSpamHint =>
      'Email có thể mất vài phút để đến. Bạn nhớ kiểm tra cả thư mục Spam nhé.';

  @override
  String get authReturnToLogin => 'Về đăng nhập';

  @override
  String get authEmailRateLimited =>
      'Bạn đã gửi quá nhiều yêu cầu. Vui lòng chờ rồi thử lại.';

  @override
  String get authEmailWait => 'Vui lòng chờ để gửi lại';

  @override
  String get registerNameLength => 'Họ tên cần từ 2 đến 100 ký tự.';

  @override
  String get forgotPasswordTitle => 'Quên mật khẩu?';

  @override
  String get forgotPasswordDescription =>
      'Nhập email tài khoản để nhận mã xác thực gồm 6 chữ số.';

  @override
  String get forgotPasswordSendLink => 'Gửi mã xác thực';

  @override
  String get authOtpTitle => 'Xác thực email';

  @override
  String get authRegisterOtpDescription =>
      'Nhập mã 6 số đã gửi đến email để hoàn tất đăng ký tài khoản.';

  @override
  String get authResetOtpDescription =>
      'Nếu email này liên kết với tài khoản, mã 6 số đã được gửi. Bạn hãy kiểm tra cả hộp thư rác.';

  @override
  String get authOtpLabel => 'Mã 6 số';

  @override
  String get authOtpVerify => 'Xác thực';

  @override
  String get authOtpInvalid => 'Vui lòng nhập đủ 6 chữ số.';

  @override
  String get authOtpExpired => 'Mã đã hết hạn. Hãy yêu cầu mã mới.';

  @override
  String authOtpExpires(String time) {
    return 'Mã còn hiệu lực $time';
  }

  @override
  String get authOtpResend => 'Gửi lại';

  @override
  String get registrationSuccessTitle => 'Đăng ký thành công';

  @override
  String get registrationSuccessDescription =>
      'Tài khoản của bạn đã sẵn sàng. Hãy đăng nhập để bắt đầu hành trình học của bạn.';

  @override
  String authOtpResendIn(String time) {
    return 'Gửi lại sau $time';
  }

  @override
  String get authOtpSending => 'Đang gửi mã...';

  @override
  String get authOtpEditEmail => 'Đổi email';

  @override
  String get authOtpFailed =>
      'Chưa thể xác thực. Hãy kiểm tra mã mới nhất; mã có thể sai, hết hạn hoặc đã được sử dụng.';

  @override
  String get authOtpResendFailed => 'Chưa gửi được mã mới. Vui lòng thử lại.';

  @override
  String get authOtpNewCode => 'Nhận mã xác thực mới';

  @override
  String get authResetTitle => 'Đặt mật khẩu mới';

  @override
  String get authPasswordRules =>
      'Dùng 8-72 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt (@#\$%^&+=!), không có khoảng trắng.';

  @override
  String get authResetSubmit => 'Lưu mật khẩu mới';

  @override
  String get authResetExpired =>
      'Phiên xác thực đã hết hạn. Hãy nhận mã mới để tiếp tục.';

  @override
  String get authResetFailed =>
      'Mật khẩu chưa được thay đổi. Hãy thử lại hoặc nhận mã mới nếu phiên xác thực không còn hợp lệ.';

  @override
  String get authResetSuccess =>
      'Đã đổi mật khẩu. Bạn có thể đăng nhập bằng mật khẩu mới.';

  @override
  String get forgotPasswordEmailDescription =>
      'Nếu email thuộc tài khoản đủ điều kiện, hãy nhập mã xác thực 6 số rồi đặt mật khẩu mới.';

  @override
  String get forgotPasswordFailed =>
      'Chưa thể gửi yêu cầu. Vui lòng kiểm tra kết nối và thử lại.';

  @override
  String get rlgLevelFilter => 'Cấp độ';

  @override
  String get rlgGrammarFilter => 'Chủ điểm';

  @override
  String get practiceReadingDescription => 'Đọc hiểu theo chủ đề';

  @override
  String get practiceListeningDescription => 'Nghe và nắm ý chính';

  @override
  String get practiceGrammarDescription => 'Nắm quy tắc, dùng đúng câu';

  @override
  String get rlgQuestions => 'Câu hỏi';

  @override
  String get rlgQuestionAnswered => 'Đã trả lời';

  @override
  String get rlgQuestionNotAnswered => 'Chưa trả lời';

  @override
  String get speakingRetryExhausted =>
      'Phiên này đã hết lượt thử lại. Hãy quay về luyện tập để bắt đầu phiên mới.';

  @override
  String get rlgFirstAttempt =>
      'Lần nộp đầu tiên sẽ được tính cho bài tập này.';

  @override
  String get assignmentNewSession =>
      'Phiên này bắt đầu trước khi giao bài. Hãy bắt đầu phiên mới để làm bài tập.';

  @override
  String get rlgReading => 'Luyện đọc';

  @override
  String get rlgListening => 'Luyện nghe';

  @override
  String get rlgGrammar => 'Ngữ pháp';

  @override
  String get rlgPracticeSubtitle => 'Đọc, nghe và vận dụng tiếng Anh';

  @override
  String get rlgAllLevels => 'Mọi cấp độ';

  @override
  String get rlgAllGrammar => 'Mọi chủ điểm';

  @override
  String get rlgCatalogEmpty => 'Chưa có bài luyện phù hợp';

  @override
  String get rlgHistory => 'Lịch sử luyện tập';

  @override
  String get rlgHistoryEmpty => 'Chưa có lượt làm đã nộp';

  @override
  String get rlgMore => 'Xem thêm';

  @override
  String get rlgSubmit => 'Nộp bài';

  @override
  String get rlgSubmitTitle => 'Nộp bài luyện?';

  @override
  String get rlgSubmitBody =>
      'Bạn có thể kiểm tra lại câu trả lời trước khi nộp. Kết quả và giải thích sẽ có sau khi chấm bài.';

  @override
  String get rlgCancel => 'Kiểm tra lại';

  @override
  String rlgQuestion(int number) {
    return 'Câu $number';
  }

  @override
  String rlgAnswered(int done, int total) {
    return 'Đã trả lời $done/$total câu';
  }

  @override
  String get rlgUnanswered => 'Câu chưa trả lời';

  @override
  String get rlgAnswerHint => 'Nhập câu trả lời';

  @override
  String get rlgCorrectionHint => 'Nhập từ hoặc cụm từ thay thế';

  @override
  String get rlgOrdering => 'Sắp xếp thành câu';

  @override
  String get rlgMatching => 'Ghép các cặp tương ứng';

  @override
  String get rlgTrue => 'Đúng';

  @override
  String get rlgFalse => 'Sai';

  @override
  String get rlgNotGiven => 'Không đề cập';

  @override
  String get rlgRule => 'Ghi nhớ';

  @override
  String get rlgPassage => 'Bài đọc';

  @override
  String rlgListeningCount(int count, int recommended) {
    return 'Đã nghe $count lần · Khuyến nghị $recommended lần';
  }

  @override
  String get rlgListenLimit => 'Đã đạt giới hạn 100 lần nghe của bài này.';

  @override
  String get rlgAudioError =>
      'Không phát được âm thanh. Thử lại khi kết nối ổn định.';

  @override
  String get rlgPlay => 'Phát';

  @override
  String get rlgPause => 'Tạm dừng';

  @override
  String get rlgReplayAudio => 'Nghe lại từ đầu';

  @override
  String get rlgResults => 'Kết quả bài luyện';

  @override
  String get rlgAnswerReview => 'Chi tiết câu trả lời';

  @override
  String get rlgCorrectStatus => 'Chính xác';

  @override
  String get rlgReviewNeeded => 'Cần xem lại';

  @override
  String rlgCorrectCount(int correct, int total) {
    return '$correct/$total câu đúng';
  }

  @override
  String rlgDuration(int seconds) {
    return '$seconds giây';
  }

  @override
  String get rlgSelected => 'Câu trả lời của bạn';

  @override
  String get rlgExpected => 'Đáp án';

  @override
  String get rlgExplanation => 'Giải thích';

  @override
  String get rlgTranscript => 'Nội dung bài nghe';

  @override
  String get rlgReplay => 'Làm lại';

  @override
  String get rlgDone => 'Hoàn tất';

  @override
  String get rlgPending =>
      'Chưa nhận được kết quả. Câu trả lời đã được giữ nguyên để gửi lại an toàn.';

  @override
  String get rlgRetrySubmit => 'Gửi lại bài';

  @override
  String get rlgLinkPending =>
      'Bài luyện đã chấm xong. Bài tập giáo viên đang chờ xác nhận nộp.';

  @override
  String get rlgLinkRetry => 'Nộp bài tập';

  @override
  String get rlgLinked => 'Đã nộp bài tập';

  @override
  String get rlgStorageError =>
      'Chưa lưu được nháp trên thiết bị. Hãy thử lại trước khi rời màn hình.';

  @override
  String get rlgUnavailable =>
      'Bài luyện không còn khả dụng. Hãy chọn bài khác.';

  @override
  String get rlgChanged => 'Bài luyện đã được cập nhật. Hãy bắt đầu lượt mới.';

  @override
  String get rlgExpired => 'Lượt làm không còn khả dụng. Hãy bắt đầu lại.';

  @override
  String get rlgInvalid =>
      'Câu trả lời hoặc lượt làm chưa hợp lệ. Hãy kiểm tra lại bài.';

  @override
  String get rlgError => 'Chưa tải được bài. Vui lòng thử lại.';

  @override
  String get rlgCatalog => 'Danh sách bài luyện';

  @override
  String get rlgBusyExit =>
      'Bài đang được nộp. Vui lòng đợi phản hồi để tránh mất trạng thái.';

  @override
  String rlgBest(int score) {
    return 'Cao nhất: $score/100';
  }

  @override
  String rlgMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String get rlgDraftConflict =>
      'Có một bài tập khác đang chờ nộp với lượt làm này. Hãy hoàn tất bài đó trước.';

  @override
  String get progressSubtitle => 'Nhìn lại sự tiến bộ của bạn.';

  @override
  String progressStudiedDays(int count) {
    return 'Đã học $count ngày trong 7 ngày qua';
  }

  @override
  String get progressStudied => 'Đã học';

  @override
  String get progressNotStudied => 'Chưa ghi nhận học';

  @override
  String get progressCurrentValue => 'Hiện tại';

  @override
  String get progressTargetValue => 'Mục tiêu';

  @override
  String get progressCompletion => 'Hoàn thành';

  @override
  String get progressActivityHint => 'Thời gian học và nhịp học mỗi ngày';

  @override
  String get progressSkillsHint => 'Điểm số, thay đổi và kết quả luyện tập';

  @override
  String get progressMilestonesHint =>
      'Mục tiêu tiếp theo và thành tích đã đạt';

  @override
  String get progressAbility => 'Năng lực hiện tại';

  @override
  String get progressMastery => 'Điểm năng lực';

  @override
  String get progressActivity => 'Nhịp học của bạn';

  @override
  String get progressMinutes => 'Phút học';

  @override
  String get homeTodayMinutes => 'Phút học hôm nay';

  @override
  String homeReviewDueTitle(int count) {
    return 'Ôn lại $count từ hôm nay';
  }

  @override
  String get homeReviewDueSubtitle => 'Ôn ngắn gọn để ghi nhớ những gì đã học.';

  @override
  String get homeNoDueWords => 'Chưa cần ôn tập';

  @override
  String get homeDiscover => 'Khám phá';

  @override
  String get homeNoDueWordsBody => 'Thêm vài từ mới để tiếp tục nhịp học nhé.';

  @override
  String get homeReviewNow => 'Ôn ngay';

  @override
  String get homeExplorePractice => 'Khám phá bài luyện tập';

  @override
  String get progressDailyMinutesTitle => 'Thời gian học theo ngày';

  @override
  String get progressDailyMasteryTitle => 'Năng lực theo ngày';

  @override
  String progressPeak(String value) {
    return 'Cao nhất: $value';
  }

  @override
  String get progressDayDetailsTitle => 'Chi tiết ngày';

  @override
  String get progressKeepRhythmTitle => 'Giữ nhịp học mỗi ngày';

  @override
  String get progressKeepRhythmBody =>
      'Tiếp tục với các hoạt động phù hợp trong kế hoạch hôm nay.';

  @override
  String get progressStudyToday => 'Học ngay hôm nay';

  @override
  String get progressPoints => 'Năng lực';

  @override
  String progressRange(int count) {
    return '$count ngày';
  }

  @override
  String progressDayMinutes(int count) {
    return '$count phút';
  }

  @override
  String progressDayActivities(int count) {
    return '$count hoạt động';
  }

  @override
  String get progressNoData => 'Chưa có đánh giá';

  @override
  String get progressNoHistory => 'Lịch sử học tập sẽ xuất hiện tại đây.';

  @override
  String get progressPlacementSource => 'Theo kiểm tra đầu vào';

  @override
  String get progressPracticeSource => 'Theo luyện tập';

  @override
  String get progressLowEvidence => 'Dữ liệu luyện tập còn ít';

  @override
  String get progressUp => 'Tăng';

  @override
  String get progressDown => 'Giảm';

  @override
  String get progressStable => 'Ổn định';

  @override
  String get progressChanges => 'Thay đổi & Cần củng cố';

  @override
  String progressCompared(String date) {
    return 'So với $date';
  }

  @override
  String progressDelta(String value) {
    return '$value điểm';
  }

  @override
  String get progressNoChanges => 'Chưa có thay đổi đáng kể trong kỳ.';

  @override
  String get progressFocus => 'Đề xuất ưu tiên củng cố';

  @override
  String get progressFocusEmpty => 'Chưa có kỹ năng được đề xuất củng cố.';

  @override
  String get progressMilestones => 'Cột mốc học tập';

  @override
  String get progressNextMilestone => 'Cột mốc tiếp theo';

  @override
  String get progressAchieved => 'Đã đạt';

  @override
  String get progressNoMilestones => 'Các cột mốc sẽ xuất hiện khi bạn học.';

  @override
  String progressStreakMilestone(String value) {
    return 'Chuỗi $value ngày';
  }

  @override
  String progressActivityMilestone(String value) {
    return '$value hoạt động học';
  }

  @override
  String progressSkillMilestone(String skill, String value) {
    return '$skill: $value điểm';
  }

  @override
  String get progressModuleMilestone => 'Hoàn thành bài học';

  @override
  String get progressWeekMilestone => 'Hoàn thành chặng học';

  @override
  String get progressRoadmapMilestone => 'Hoàn thành lộ trình';

  @override
  String get progressMoreMilestones => 'Tất cả thành tích';

  @override
  String get progressMilestoneJourney => 'Hành trình cột mốc';

  @override
  String get progressUpcomingGoals => 'Mục tiêu tiếp theo';

  @override
  String get progressLearnNow => 'Học ngay';

  @override
  String progressMilestoneCount(int count) {
    return '$count cột mốc';
  }

  @override
  String progressMilestoneRemaining(String amount, String milestone) {
    return 'Còn $amount · $milestone';
  }

  @override
  String progressMilestonePoints(String value) {
    return '$value điểm';
  }

  @override
  String progressMilestoneDays(String value) {
    return '$value ngày';
  }

  @override
  String progressMilestoneActivities(String value) {
    return '$value hoạt động';
  }

  @override
  String progressMilestoneWeeks(String value) {
    return '$value chặng';
  }

  @override
  String get progressMilestoneStreakHint =>
      'Duy trì việc học mỗi ngày liên tục';

  @override
  String get progressMilestoneActivityHint =>
      'Tích lũy qua các hoạt động học tập';

  @override
  String get progressMilestoneRoadmapHint =>
      'Hoàn tất nội dung học trong lộ trình';

  @override
  String get progressMilestoneSkillHint =>
      'Nâng cao năng lực qua các bài luyện tập';

  @override
  String get progressKeepStreak => 'Học hôm nay để duy trì chuỗi.';

  @override
  String get progressPlacementRequired =>
      'Hoàn thành kiểm tra đầu vào để xem năng lực của bạn.';

  @override
  String get progressSkillDetail => 'Chi tiết kỹ năng';

  @override
  String get progressRecentScore => 'Điểm gần nhất';

  @override
  String get progressEvidenceLabel => 'Dữ liệu luyện tập';

  @override
  String get progressLastPracticeLabel => 'Lần luyện gần nhất';

  @override
  String progressEvidence(int count) {
    return 'Số dữ liệu luyện tập: $count';
  }

  @override
  String progressLastPractice(String date) {
    return 'Luyện gần nhất: $date';
  }

  @override
  String get progressOpenReport => 'Xem chi tiết';

  @override
  String progressChartDay(String date, String value) {
    return '$date, $value';
  }

  @override
  String get roundWords => 'Luyện từ vựng';

  @override
  String get roundNextWord => 'Chơi từ tiếp theo';

  @override
  String get roundNotStarted => 'Chưa bắt đầu';

  @override
  String get roundInProgress => 'Đang chơi';

  @override
  String get roundReplayNeeded => 'Cần chơi lại';

  @override
  String get roundCompleted => 'Đã hoàn thành';

  @override
  String get roundExperience => 'Điểm kinh nghiệm';

  @override
  String get roundGameBreakdown => 'Dạng bài đã hoàn thành';

  @override
  String get roundReplayReason => 'Chơi lại từ này để được tính vào bài tập.';

  @override
  String get roundAssignments => 'Bài tập';

  @override
  String get roundVocabularyModule => 'Từ vựng';

  @override
  String get roundSpeakingModule => 'Luyện nói';

  @override
  String get roundPronunciationModule => 'Phát âm';

  @override
  String get roundStartSpeaking => 'Bắt đầu luyện nói';

  @override
  String get roundStartPronunciation => 'Bắt đầu luyện phát âm';

  @override
  String get roundSubmitFailure =>
      'Chưa thể nộp kết quả. Hãy mở lại bài tập để thử lại.';

  @override
  String get roundSubmit => 'Nộp bài';

  @override
  String get roundResubmit => 'Nộp lại';

  @override
  String get roundSubmission => 'Kết quả chấm';

  @override
  String get roundUnavailable => 'Nội dung bài tập tạm thời không khả dụng.';

  @override
  String get roundMissingWords =>
      'Hoàn thành các từ được đánh dấu trước khi nộp bài.';

  @override
  String get roundNoDeadline => 'Không có hạn nộp';

  @override
  String get roundDeadline => 'Hạn nộp';

  @override
  String get assignmentDateRangeTitle => 'Chọn khoảng hạn nộp';

  @override
  String get assignmentClearDateRange => 'Xóa khoảng ngày';

  @override
  String get assignmentNoDateMatches => 'Không có bài tập phù hợp với bộ lọc.';

  @override
  String get roundSubmitted => 'Đã nộp';

  @override
  String get roundLate => 'Nộp muộn';

  @override
  String get roundGraded => 'Đã chấm';

  @override
  String get roundAll => 'Tất cả';

  @override
  String get roundTodo => 'Chưa nộp';

  @override
  String get roundNoAssignments => 'Chưa có bài tập nào.';

  @override
  String get roundNotSubmitted => 'Chưa nộp bài';

  @override
  String get roundUnsupportedAssignment => 'Loại bài tập này chưa được hỗ trợ.';

  @override
  String get roundTeacherFeedback => 'Nhận xét của giáo viên';

  @override
  String get roundTeacherScore => 'Điểm giáo viên';

  @override
  String get roundListenFeedback => 'Nghe nhận xét';

  @override
  String get roundFeedbackPending => 'Chưa có nhận xét từ giáo viên.';

  @override
  String get roundPracticeResults => 'Kết quả luyện tập';

  @override
  String get roundSubmittedWords => 'Từ vựng đã nộp';

  @override
  String get roundNeedsReview => 'Cần ôn lại';

  @override
  String get roundAttempts => 'Số lượt chơi';

  @override
  String get roundAverageScore => 'Điểm trung bình';

  @override
  String get roundTopicHistory => 'Tổng quan chủ đề';

  @override
  String get roundWrongWords => 'Từ cần luyện thêm';

  @override
  String get roundSpeedBonus => 'Thưởng tốc độ';

  @override
  String get roundTypeAnswer => 'Nhập từ còn thiếu';

  @override
  String get roundMatchMeaning => 'Chọn nghĩa của từ';

  @override
  String get roundUpgrade => 'Nâng cấp gói';

  @override
  String get roundAccessLost => 'Bạn không còn quyền truy cập bài tập này.';

  @override
  String get billingTitle => 'Nâng cấp gói';

  @override
  String get billingIntro => 'Chọn gói phù hợp, cùng nhau tiến xa hơn';

  @override
  String get billingFree => 'Miễn phí';

  @override
  String get billingSelected => 'Đang chọn';

  @override
  String get billingCompare => 'Gói nâng cấp có gì?';

  @override
  String get billingPlanLabel => 'Gói học';

  @override
  String billingTutorDailyLimit(int count) {
    return 'Gia sư AI: $count câu hỏi mỗi ngày';
  }

  @override
  String get billingBenefits => 'Quyền lợi';

  @override
  String get billingDuration => 'Thời hạn';

  @override
  String get billingBasicDescription =>
      'Học tiếng Anh với các tính năng và hạn mức cơ bản.';

  @override
  String get billingBasicPlan => 'Basic';

  @override
  String get billingYourPlan => 'Gói của bạn';

  @override
  String get billingRenew => 'Quản lý gia hạn';

  @override
  String get billingBasicFocus => 'Học cơ bản';

  @override
  String get billingPremiumFocus => 'Mở rộng AI';

  @override
  String get billingProFocus => 'Có giáo viên';

  @override
  String get billingBenefitCore => 'Tính năng học cơ bản';

  @override
  String get billingBenefitAi => 'Không giới hạn lượt dùng AI';

  @override
  String get billingBenefitScenarios => 'Tạo tối đa 20 tình huống riêng';

  @override
  String get billingBenefitTurns => '20 lượt nói mỗi phiên';

  @override
  String get billingBenefitTeacher => 'Giáo viên theo dõi tiến độ';

  @override
  String get billingBenefitFeedback => 'Giáo viên giao bài và nhận xét';

  @override
  String get billingBenefitAiDaily => 'Lượt hỏi gia sư AI / ngày';

  @override
  String get billingBenefitScenariosShort => 'Kịch bản tự tạo';

  @override
  String get billingBenefitTurnsShort => 'Lượt nói / phiên';

  @override
  String get billingBenefitConversations => 'Hội thoại AI / ngày';

  @override
  String get billingBenefitRoadmap => 'Lộ trình cá nhân hóa';

  @override
  String get billingBenefitBasicContent => 'Nội dung học cơ bản';

  @override
  String get billingBenefitCourses => 'Tham gia khóa học';

  @override
  String get billingBenefitTeacherCourse =>
      'Khóa học chuyên sâu cùng giáo viên';

  @override
  String get billingIncluded => 'Đã có gói cao hơn';

  @override
  String get billingNotIncluded => 'Không bao gồm quyền lợi này';

  @override
  String get billingPremiumDifference =>
      'Hơn Free: mở rộng luyện nói và tự tạo tình huống với AI.';

  @override
  String get billingProDifference =>
      'Toàn bộ Premium, thêm giáo viên đồng hành.';

  @override
  String get billingCatalogDetails => 'Chi tiết gói';

  @override
  String get billingHeading => 'Gói học dành cho bạn';

  @override
  String get billingOptions => 'Tùy chọn gói';

  @override
  String get billingPriceUnavailable => 'Giá chưa khả dụng';

  @override
  String get billingNotOpen => 'Chưa thể đăng ký gói';

  @override
  String get billingKeepLearning => 'Bạn vẫn có thể học với gói hiện tại.';

  @override
  String get billingCurrentPlan => 'Gói hiện tại';

  @override
  String get billingBasicAccess => 'Tiếp tục học theo nhịp của bạn.';

  @override
  String get billingPaidAccess =>
      'Quyền lợi theo gói của bạn đang được áp dụng.';

  @override
  String get billingLoading => 'Đang tải gói...';

  @override
  String get billingQuerying => 'Đang tải giá...';

  @override
  String get billingBuy => 'Chọn gói';

  @override
  String get billingUpgrade => 'Nâng cấp PRO MAX';

  @override
  String get billingCurrent => 'Đang sử dụng';

  @override
  String get billingUnavailable => 'Gói hiện chưa khả dụng';

  @override
  String get billingItemUnavailable =>
      'Gói này hiện chưa thể mua trên Google Play. Vui lòng kiểm tra tài khoản Google Play và bản cài ứng dụng, rồi thử lại.';

  @override
  String get billingOfferChanged =>
      'Giá hoặc kỳ hạn vừa được cập nhật. Vui lòng xem lại thông tin gói trước khi tiếp tục thanh toán.';

  @override
  String get billingAlreadyOwned =>
      'Tài khoản Google Play đã có gói này. Vui lòng liên hệ hỗ trợ nếu quyền lợi chưa được cập nhật.';

  @override
  String get billingReload => 'Tải lại gói';

  @override
  String get billingRestore => 'Khôi phục giao dịch';

  @override
  String get billingManage => 'Quản lý gói';

  @override
  String get billingSecure =>
      'Thanh toán qua Google Play. Giá và điều kiện được xác nhận trước khi mua.';

  @override
  String get billingAutoRenew => 'Tự động gia hạn';

  @override
  String get billingNotRenewing => 'Đã tắt gia hạn';

  @override
  String billingExpires(String date) {
    return 'Hiệu lực đến $date';
  }

  @override
  String get billingLaunching => 'Đang mở thanh toán...';

  @override
  String get billingWaiting => 'Đang chờ thanh toán...';

  @override
  String get billingVerifying => 'Đang xác minh giao dịch...';

  @override
  String get billingRestoring => 'Đang khôi phục giao dịch...';

  @override
  String get billingPending => 'Giao dịch đang chờ thanh toán';

  @override
  String get billingRestored => 'Đã khôi phục gói đăng ký.';

  @override
  String get billingSuccess => 'Đã cập nhật gói của bạn.';

  @override
  String get billingNoPurchases => 'Không có giao dịch để khôi phục.';

  @override
  String get billingCanceled => 'Bạn đã hủy thanh toán.';

  @override
  String get billingInactive =>
      'Giao dịch này không còn quyền lợi đang hoạt động.';

  @override
  String get billingInvalidPurchase =>
      'Chưa thể xác minh giao dịch này. Vui lòng liên hệ hỗ trợ.';

  @override
  String get billingOtherAccount =>
      'Gói đăng ký này đang liên kết với một tài khoản NexLingo khác. Vui lòng đăng nhập tài khoản đã mua gói hoặc sử dụng tài khoản cửa hàng khác để đăng ký.';

  @override
  String get billingAppleMonth => '/ tháng';

  @override
  String get billingAppleRenewal =>
      'Gói tự động gia hạn hằng tháng trừ khi bạn hủy ít nhất 24 giờ trước khi kỳ hiện tại kết thúc. Bạn có thể quản lý hoặc hủy gói trong tài khoản Apple.';

  @override
  String get billingAppleOwned =>
      'Tài khoản Apple đã có gói này. Hãy thử khôi phục giao dịch.';

  @override
  String get billingAppleUnavailable =>
      'Gói này hiện chưa có trên App Store. Vui lòng thử lại sau.';

  @override
  String get billingTestSubscription => 'Gói thử nghiệm Sandbox';

  @override
  String get billingConfiguration =>
      'Chưa thể mở đăng ký gói. Vui lòng thử lại sau.';

  @override
  String get billingStoreUnavailable =>
      'Chưa thể tải thông tin thanh toán. Vui lòng thử lại sau.';

  @override
  String get billingNetwork =>
      'Kết nối bị gián đoạn. Vui lòng thử lại khi có mạng.';

  @override
  String get billingRefreshFailed =>
      'Chưa tải được gói hiện tại. Vui lòng tải lại.';

  @override
  String get billingCompletionFailed =>
      'Chưa thể hoàn tất giao dịch. Vui lòng liên hệ hỗ trợ nếu quyền lợi chưa được cập nhật.';

  @override
  String get billingError =>
      'Chưa thể xử lý giao dịch. Vui lòng liên hệ hỗ trợ nếu vấn đề vẫn tiếp diễn.';

  @override
  String billingDays(int count) {
    return '/ $count ngày';
  }

  @override
  String billingWeeks(int count) {
    return '/ $count tuần';
  }

  @override
  String billingMonths(int count) {
    return '/ $count tháng';
  }

  @override
  String billingYears(int count) {
    return '/ $count năm';
  }

  @override
  String get homePersonalizationTitle => 'Không gian của bạn';

  @override
  String get homePersonalizationBody =>
      'Chọn một khung cảnh yêu thích cho hành trình học tập.';

  @override
  String get homePersonalize => 'Đổi khung cảnh';

  @override
  String get homeSeasonSpring => 'Xuân';

  @override
  String get homeSeasonSummer => 'Hạ';

  @override
  String get homeSeasonAutumn => 'Thu';

  @override
  String get homeSeasonWinter => 'Đông';

  @override
  String get homeSeasonApply => 'Áp dụng';

  @override
  String get homeSeasonApplied => 'Đã áp dụng';

  @override
  String get homeSeasonSpringDescription =>
      'Khởi đầu tươi mới, tràn đầy cảm hứng.';

  @override
  String get homeSeasonSummerDescription =>
      'Năng lượng tích cực cho hành trình học tập.';

  @override
  String get homeSeasonAutumnDescription =>
      'Một góc bình yên để tập trung mỗi ngày.';

  @override
  String get homeSeasonWinterDescription =>
      'Không gian ấm áp cho những mục tiêu mới.';

  @override
  String get homeSeasonSaved => 'Đã đổi khung cảnh học tập.';

  @override
  String get homeSeasonSaveError =>
      'Chưa thể lưu khung cảnh. Vui lòng thử lại.';

  @override
  String get homeVocabularyXp => 'XP từ vựng';

  @override
  String get homeMasteredWords => 'Từ đã thuộc';

  @override
  String get homeVocabularySection => 'Từ vựng của bạn';

  @override
  String get speakingSystemLabel => 'NexLingo · Hệ thống';

  @override
  String get speakingSystemInterrupted =>
      'Hiện tại mình chưa thể tiếp tục phản hồi. Cuộc hội thoại của bạn vẫn được giữ lại. Bạn có thể quay lại sau.';

  @override
  String get speakingConnectionInterrupted =>
      'Kết nối bị gián đoạn. Vui lòng thử lại.';

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get notificationsReadAll => 'Đánh dấu đã đọc tất cả';

  @override
  String get notificationsAll => 'Tất cả';

  @override
  String get notificationsYesterday => 'Hôm qua';

  @override
  String get notificationsEarlier => 'Trước đó';

  @override
  String get notificationsEmptyBody =>
      'Thông báo mới sẽ xuất hiện tại đây khi có cập nhật dành cho bạn.';

  @override
  String get notificationsUnreadEmpty => 'Bạn đã đọc hết rồi!';

  @override
  String get notificationsUnreadEmptyBody =>
      'Quay lại Tất cả để xem các thông báo trước đó.';

  @override
  String get notificationsNoLoadedMatches =>
      'Chưa có thông báo phù hợp trong phần đã tải. Tải thêm để xem tiếp.';

  @override
  String get notificationsEmpty => 'Chưa có thông báo';

  @override
  String get notificationsLoadError =>
      'Không thể cập nhật thông báo. Vui lòng thử lại.';

  @override
  String get notificationsOpenError =>
      'Không thể mở hoạt động này. Vui lòng thử lại sau.';

  @override
  String get notificationsOpen => 'Mở';

  @override
  String get notificationsLoadMore => 'Xem thêm';

  @override
  String get notificationsRead => 'Đã đọc';

  @override
  String get notificationsUnread => 'Chưa đọc';

  @override
  String get notificationsJustNow => 'Vừa xong';

  @override
  String notificationsMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String notificationsHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String get placementInvalidAudio =>
      'Chưa nhận được giọng nói rõ ràng. Vui lòng ghi âm lại câu trả lời.';

  @override
  String get placementServiceUnavailable =>
      'Dịch vụ chấm phát âm tạm thời chưa sẵn sàng. Bạn có thể gửi lại bản ghi này.';

  @override
  String get placementSubmissionProcessing =>
      'Câu trả lời đang được xử lý. Vui lòng đợi một chút rồi thử lại.';

  @override
  String get placementSubmissionConflict =>
      'Chưa thể xác nhận lượt gửi câu trả lời. Hãy tải lại câu hỏi hiện tại để tiếp tục.';

  @override
  String get placementInvalidPayload =>
      'Vui lòng kiểm tra câu trả lời trước khi gửi lại.';

  @override
  String get speakingHistoryTitle => 'Lịch sử luyện nói';

  @override
  String get speakingHistoryEmpty => 'Chưa có báo cáo luyện nói';

  @override
  String get speakingHistoryEmptyBody =>
      'Hoàn thành một cuộc hội thoại để xem đánh giá và tiến bộ của bạn tại đây.';

  @override
  String get speakingHistoryError => 'Không thể tải lịch sử';

  @override
  String get speakingHistoryErrorBody =>
      'Đã có sự cố khi tải các buổi luyện nói của bạn.';

  @override
  String get speakingHistoryTask => 'Hoàn thành';

  @override
  String get speakingHistoryFluency => 'Trôi chảy';

  @override
  String get speakingHistoryIntonation => 'Ngữ điệu';

  @override
  String get speakingStartPractice => 'Bắt đầu luyện nói';

  @override
  String get speakingEvaluationTitle =>
      'AI đang đánh giá cuộc hội thoại của bạn';

  @override
  String get speakingEvaluationBody =>
      'NexLingo đang phân tích độ trôi chảy, khả năng hoàn thành nhiệm vụ và ngữ điệu.';

  @override
  String get speakingEvaluationFailedBody =>
      'Đã xảy ra sự cố khi phân tích cuộc hội thoại của bạn.';

  @override
  String get speakingEvaluationCanLeave =>
      'Bạn không cần chờ ở đây. Bạn có thể xem lại kết quả sau.';

  @override
  String get speakingReturnToList => 'Quay lại Luyện nói';

  @override
  String get speakingReportChecking => 'Đang tải báo cáo';

  @override
  String get speakingReportNotReady => 'Báo cáo chưa sẵn sàng.';

  @override
  String get speakingReportComeBackLater =>
      'Vui lòng quay lại sau để xem kết quả.';

  @override
  String get speakingReportLoadError =>
      'Chưa thể cập nhật báo cáo. Kéo xuống để thử lại.';

  @override
  String get speakingEndEmptyConfirm =>
      'Kết thúc cuộc hội thoại này? Phiên này sẽ không tạo báo cáo đánh giá vì bạn chưa có lượt nói.';

  @override
  String get speakingEndSpokenConfirm =>
      'AI sẽ đánh giá cuộc hội thoại và tạo báo cáo cho bạn. Bạn sẽ không thể thêm câu trả lời.';

  @override
  String get speakingCheckingActive => 'Đang kiểm tra hội thoại của bạn...';

  @override
  String get speakingUnfinishedTitle => 'Bạn có hội thoại chưa kết thúc';

  @override
  String get speakingAssignmentResumeNotice =>
      'Bạn vẫn có thể tiếp tục hội thoại này, nhưng kết quả không được dùng để nộp bài tập đang chọn.';

  @override
  String get speakingUnfinishedMessage =>
      'Tiếp tục hội thoại đang dở, hoặc kết thúc hội thoại đó để bắt đầu lượt luyện mới.';

  @override
  String get speakingEndAndStart => 'Kết thúc và mở mới';

  @override
  String get speakingSwitchFailed =>
      'Chưa xác nhận được hội thoại hiện tại đã kết thúc. Hãy kiểm tra trạng thái trước khi bắt đầu phiên mới.';

  @override
  String get speakingTask => 'Xem nhiệm vụ';

  @override
  String get speakingTaskTitle => 'Nhiệm vụ hội thoại';

  @override
  String get speakingAllScenarios => 'Chọn chủ đề';

  @override
  String get speakingRecognizing => 'Đang nhận diện giọng nói...';

  @override
  String get speakingTranscriptUnavailable => 'Chưa có bản chép lời.';

  @override
  String get speakingResponseUnavailable =>
      'Hệ thống đang gặp gián đoạn. Vui lòng quay lại sau.';

  @override
  String get speakingRecordingTapStop => 'Đang thu âm, bấm để dừng';

  @override
  String get speakingTranslate => 'Dịch sang tiếng Việt';

  @override
  String get speakingHideTranslation => 'Ẩn bản dịch';

  @override
  String get speakingTranslationFailed => 'Chưa thể dịch. Bấm để thử lại.';

  @override
  String get speakingTranslating => 'Đang chuẩn bị bản dịch...';

  @override
  String get speakingRecoverPrevious => 'Kiểm tra hội thoại trước';

  @override
  String get speakingRecoveryNeeded =>
      'Thao tác trước cần được xác nhận. Hãy kiểm tra trạng thái để tiếp tục.';

  @override
  String speakingTurnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lượt trả lời',
      zero: 'Chưa có lượt trả lời',
    );
    return '$_temp0';
  }

  @override
  String get speakingEmptySessionEndUnavailable =>
      'Hội thoại chưa có lượt trả lời. Hãy nói ít nhất một câu rồi thử kết thúc lại.';

  @override
  String get deleteAccountButton => 'Xóa tài khoản';

  @override
  String get deleteAccountConfirmationTitle => 'Xóa tài khoản của bạn?';

  @override
  String get deleteAccountConfirmationMessage =>
      'Yêu cầu xóa tài khoản NexLingo sẽ được gửi để xử lý. Bạn sẽ được đăng xuất khi yêu cầu được tiếp nhận.';

  @override
  String get deleteAccountAppleSubscriptionWarning =>
      'Nếu bạn đăng ký qua App Store, Apple vẫn có thể thu phí sau khi bạn xóa tài khoản. Hãy hủy gia hạn trước khi xóa để tránh bị tính phí tiếp.';

  @override
  String get deleteAccountFailed =>
      'Chưa thể xác nhận yêu cầu xóa tài khoản. Vui lòng kiểm tra kết nối và thử lại.';

  @override
  String get loadingLabel => 'Đang tải';

  @override
  String get speakingAccepted => 'Đã nhận';

  @override
  String get speakingVoiceMessage => 'Tin nhắn thoại';

  @override
  String get setupCorrectAnswers => 'Câu trả lời đúng';

  @override
  String get setupStopAudio => 'Dừng nghe';

  @override
  String get setupPlanDetails => 'Hành trình học của bạn';

  @override
  String get setupSavedSettings =>
      'Mục tiêu mỗi ngày đã được lưu. Bạn có thể xem lại tại đây.';

  @override
  String get setupLearningContent => 'Nội dung học';

  @override
  String setupWeekLabel(int week) {
    return 'Chặng $week';
  }

  @override
  String setupModuleCount(int count) {
    return '$count hoạt động';
  }

  @override
  String setupItemCount(int count) {
    return '$count nội dung';
  }

  @override
  String get setupPauseAudio => 'Tạm dừng âm thanh';

  @override
  String get setupStepGoals => 'Mục tiêu';

  @override
  String get setupStepPlacement => 'Trình độ';

  @override
  String get setupStepRoadmap => 'Lộ trình';

  @override
  String get setupStepDailyGoal => 'Mỗi ngày';

  @override
  String get setupStepReady => 'Sẵn sàng';

  @override
  String setupStepProgress(int step, int total, String label) {
    return 'Bước $step/$total · $label';
  }

  @override
  String get setupWelcomeTitle => 'Cùng tạo lộ trình của bạn';

  @override
  String get setupWelcomeBody =>
      'Một vài câu hỏi và bài kiểm tra ngắn giúp tìm điểm bắt đầu và nhịp học phù hợp với bạn.';

  @override
  String get setupGetStarted => 'Bắt đầu';

  @override
  String get setupGoalsBody => 'Từng câu hỏi nhỏ để hiểu bạn hơn.';

  @override
  String get setupGoalsSaved => 'Đã lưu mục tiêu của bạn';

  @override
  String get setupGoalsSavedBody =>
      'Đã rõ điều bạn muốn đạt được. Tiếp theo, cùng tìm điểm bắt đầu phù hợp.';

  @override
  String get setupOptional => 'Không bắt buộc';

  @override
  String get setupAssessmentTitle => 'Cùng tìm trình độ hiện tại';

  @override
  String get setupAssessmentBody =>
      'Hãy trả lời theo khả năng của bạn. Mỗi câu hỏi giúp chọn lộ trình vừa sức hơn.';

  @override
  String get setupAssessmentShort => 'Bài kiểm tra ngắn';

  @override
  String get setupAssessmentSkills => 'Nhiều kỹ năng ngôn ngữ';

  @override
  String get setupAssessmentPersonal => 'Điểm bắt đầu phù hợp';

  @override
  String get setupCoachReady => 'Sẵn sàng nhé!';

  @override
  String get setupCoachCorrect => 'Giữ nhịp nhé!';

  @override
  String setupCoachStreak(int count) {
    return 'Đúng $count câu!';
  }

  @override
  String get setupCoachEncourage => 'Cố lên nhé!';

  @override
  String get setupCoachSupport => 'Bình tĩnh thử câu tiếp nhé.';

  @override
  String get mascotComplete => 'Hoàn thành!';

  @override
  String get setupDailyXp => 'XP mỗi ngày';

  @override
  String get placementFeedbackOverview => 'Nhận xét';

  @override
  String get placementFocusAreas => 'Cần tập trung';

  @override
  String get setupPreviousAnswer => 'Về câu trả lời vừa rồi';

  @override
  String get setupAssessmentComplete => 'Đã hoàn thành bài kiểm tra';

  @override
  String get setupResultBody =>
      'Đây là điểm bắt đầu của bạn. Lộ trình sẽ được xây dựng từ đây.';

  @override
  String get setupSkillOverview => 'Tổng quan kỹ năng';

  @override
  String get setupRoadmapBody =>
      'Trình độ bắt đầu và thời lượng học, trong một lộ trình dành cho bạn.';

  @override
  String get setupRoadmapNext =>
      'Tiếp theo, chọn mục tiêu mỗi ngày vừa sức với bạn.';

  @override
  String get setupStartingLevel => 'Trình độ bắt đầu';

  @override
  String get setupPlanDuration => 'Thời lượng lộ trình';

  @override
  String get setupDailyTitle => 'Dành một chút thời gian cho tiếng Anh';

  @override
  String get setupDailyBody =>
      'Chọn mục tiêu XP mỗi ngày phù hợp với nhịp sinh hoạt của bạn.';

  @override
  String get setupGoalLight => 'Nhẹ nhàng';

  @override
  String get setupGoalRegular => 'Đều đặn';

  @override
  String get setupGoalFocused => 'Tập trung';

  @override
  String get setupGoalIntensive => 'Tăng cường';

  @override
  String get setupGoalLightBody => 'Mục tiêu nhỏ mỗi ngày';

  @override
  String get setupGoalRegularBody => 'Duy trì nhịp học đều';

  @override
  String get setupGoalFocusedBody => 'Thêm thời gian luyện tập';

  @override
  String get setupGoalIntensiveBody => 'Mục tiêu mỗi ngày cao hơn';

  @override
  String get setupReadyTitle => 'Lộ trình của bạn đã sẵn sàng';

  @override
  String get setupReadyBody => 'Hành trình học của bạn bắt đầu từ đây.';

  @override
  String get setupReadyAction => 'Bắt đầu học';

  @override
  String get setupRoadmapThinking => 'Kết hợp mục tiêu và trình độ của bạn';

  @override
  String get setupRoadmapWaiting => 'Tìm điểm bắt đầu phù hợp';

  @override
  String get onboardingRoadmapFailedTitle => 'Chưa thể tạo lộ trình';

  @override
  String get onboardingRoadmapFailedBody =>
      'NexLingo chưa thể hoàn tất lộ trình học của bạn. Bạn có thể thử lại mà không cần làm lại các bước trước.';

  @override
  String get onboardingRoadmapTitle => 'Lộ trình của bạn';

  @override
  String onboardingRoadmapWeeks(int weeks) {
    return '$weeks chặng';
  }

  @override
  String get onboardingRoadmapEmpty => 'Chưa có thông tin tóm tắt lộ trình.';

  @override
  String get onboardingRoadmapLoadError =>
      'Chưa thể tải lộ trình. Bạn hãy thử lại.';

  @override
  String get onboardingStudySettings => 'Thiết lập học tập';

  @override
  String get onboardingReminder => 'Nhắc nhở học tập';

  @override
  String get onboardingReminderOff => 'Chưa đặt';

  @override
  String get onboardingFinishTitle => 'Sẵn sàng bắt đầu';

  @override
  String get onboardingFinishBody =>
      'Lộ trình và mục tiêu học của bạn đã được thiết lập.';

  @override
  String get onboardingFinishAction => 'Hoàn tất';

  @override
  String get onboardingRoadmapWaitingTitle => 'Đang tạo lộ trình cho bạn';

  @override
  String get onboardingRoadmapWaitingBody =>
      'NexLingo đang dựa trên trình độ và mục tiêu của bạn để xây dựng lộ trình học phù hợp.';

  @override
  String get onboardingRoadmapReturnLater =>
      'Bạn có thể chờ tại đây hoặc quay lại sau.';

  @override
  String get onboardingRoadmapLongWait =>
      'Việc tạo lộ trình đang mất nhiều thời gian hơn dự kiến.';

  @override
  String get onboardingRecoveryNetworkTitle => 'Chưa thể cập nhật tiến trình';

  @override
  String get onboardingRecoveryNetworkBody =>
      'Kết nối đang không ổn định. Bạn hãy thử lại sau ít phút.';

  @override
  String get onboardingRecoverySaved => 'Kết quả của bạn đã được lưu.';

  @override
  String get onboardingRecoveryCheckAgain => 'Kiểm tra lại';

  @override
  String get onboardingRecoveryBack => 'Quay lại';

  @override
  String get onboardingRecoveryHubTitle => 'Tiến trình thiết lập của bạn';

  @override
  String get onboardingRecoveryHubBody =>
      'Kiểm tra cập nhật khi bạn sẵn sàng tiếp tục.';

  @override
  String get onboardingRecoveryCompleted => 'Đã hoàn thành';

  @override
  String get onboardingRecoveryPending => 'Chưa có xác nhận';

  @override
  String get learnSubtitle => 'Học mỗi ngày, tiến bộ từng chút một!';

  @override
  String get learnModes => 'Chế độ học tập';

  @override
  String get learnExplore => 'Khám phá thêm';

  @override
  String get learnProgressTitle => 'Tiến độ từ vựng';

  @override
  String get learnProgressJourney =>
      'Đang trên hành trình mở rộng vốn từ của bạn';

  @override
  String get learnProgressEmpty => 'Bắt đầu với những từ đầu tiên.';

  @override
  String get learnProgressUnavailable => 'Tiến độ sẽ hiển thị khi có dữ liệu.';

  @override
  String learnProgressCount(int mastered, int total) {
    return '$mastered/$total từ đã thành thạo';
  }

  @override
  String get learnReviewSubtitle => 'Ôn lại những từ bạn đã học';

  @override
  String get learnTopicsSubtitle => 'Khám phá danh sách chủ đề từ vựng';

  @override
  String get learnFlashcardsSubtitle => 'Luyện tập với các thẻ từ vựng';

  @override
  String get homeDailyEncouragement => 'Từng bước nhỏ. Tiến bộ lớn.';

  @override
  String get homeContinueTitle => 'Tiếp tục học nhé!';

  @override
  String get homeContinueSubtitle =>
      'Mỗi bước nhỏ đưa bạn đến gần mục tiêu hơn.';

  @override
  String get homeStreak => 'Ngày liên tiếp';

  @override
  String get homeStatsLoading => 'Đang tải tiến độ...';

  @override
  String get homeStatsError => 'Chưa cập nhật được thống kê.';

  @override
  String get homeStatsEmpty => 'Chưa có thống kê học tập.';

  @override
  String get homeReviewLoading => 'Đang kiểm tra từ cần ôn...';

  @override
  String get homeReviewError => 'Chưa cập nhật được danh sách ôn tập.';

  @override
  String get homeReviewUnknown =>
      'Chọn hoạt động phù hợp với nhịp học của bạn.';

  @override
  String get homeToday => 'Hôm nay';

  @override
  String get homeQuickActions => 'Bạn muốn học gì?';

  @override
  String get homeQuickPronunciation => 'Phát âm';

  @override
  String get homeQuickSpeaking => 'Luyện nói';

  @override
  String get homeQuickGames => 'Trò chơi';

  @override
  String get homeRecommended => 'Dành cho bạn';

  @override
  String get homeGreeting => 'Xin chào,';

  @override
  String get homeGreetingMorning => 'Chào buổi sáng,';

  @override
  String get homeGreetingAfternoon => 'Chào buổi chiều,';

  @override
  String get homeGreetingEvening => 'Chào buổi tối,';

  @override
  String get homeLearnEveryDay => 'Học tốt hơn mỗi ngày';

  @override
  String get homeDailyPlan => 'Kế hoạch hôm nay';

  @override
  String get homeReadyToBegin => 'Sẵn sàng bắt đầu?';

  @override
  String get homeExploreWords => 'Khám phá từ mới';

  @override
  String get homeBuildHabit => 'Giữ nhịp học mỗi ngày';

  @override
  String get homeTodayPlanQuestion => 'Hôm nay học gì?';

  @override
  String get homeTodayPlanDiscover =>
      'Khám phá các bài học được gợi ý cho bạn.';

  @override
  String homeTodayPlanPreview(String activity) {
    return 'Gợi ý: $activity.';
  }

  @override
  String get homeReviewWords => 'Ôn tập từ vựng';

  @override
  String get homeSuggestions => 'Gợi ý cho bạn';

  @override
  String get homeBannerSpeakingTitle => 'Luyện nói mỗi ngày';

  @override
  String get homeBannerSpeakingBody =>
      'Tập giao tiếp qua các tình huống thực tế.';

  @override
  String get homeBannerSpeakingLabel => 'SPEAKING';

  @override
  String get homeBannerPronunciationLabel => 'IPA';

  @override
  String get homeBannerGamesTitle => 'Chơi cùng từ vựng';

  @override
  String get homeBannerGamesBody => 'Luyện từ qua những trò chơi nhỏ.';

  @override
  String get homeBannerTry => 'Thử ngay';

  @override
  String get homeBannerPlay => 'Chơi ngay';

  @override
  String get homeBannerExplore => 'Khám phá thêm';

  @override
  String get homeVocabularyProgress => 'Tiến độ từ vựng';

  @override
  String get homeJourney => 'Hành trình của bạn';

  @override
  String get homeNotificationsUnavailable => 'Thông báo chưa khả dụng';

  @override
  String get homeVocabularySubtitle => 'Học từ qua ngữ cảnh';

  @override
  String get homePronunciationSubtitle => 'Nghe và nói rõ hơn';

  @override
  String get homeSpeakingAction => 'Luyện nói AI';

  @override
  String get homeSpeakingSubtitle => 'Thử một cuộc hội thoại';

  @override
  String get homeGamesSubtitle => 'Chơi cùng từ vựng';

  @override
  String get homeConversationSuggestion => 'Cùng luyện hội thoại nhé';

  @override
  String get homeConversationHint =>
      'Chọn một tình huống và luyện nói cùng trợ lý AI.';

  @override
  String get homeReviewHint =>
      'Ôn lại từng từ trong danh sách đến hạn của bạn.';

  @override
  String get homeBegin => 'Bắt đầu';

  @override
  String get homeOverallVocabulary => 'Tổng tiến độ từ vựng';

  @override
  String get homeViewProgress => 'Xem tiến độ từ vựng';

  @override
  String get speakingTitle => 'Luyện nói mỗi ngày';

  @override
  String get speakingTextInput => 'Nhập câu trả lời';

  @override
  String get speakingTextLabel => 'Câu trả lời của bạn';

  @override
  String get speakingTextValidation => 'Nhập câu trả lời từ 1 đến 4.000 ký tự.';

  @override
  String get speakingSend => 'Gửi';

  @override
  String get speakingHints => 'Gợi ý';

  @override
  String get speakingRequestHints => 'Lấy gợi ý';

  @override
  String get speakingHintsEmpty => 'Chưa có gợi ý.';

  @override
  String get speakingEnd => 'Kết thúc hội thoại';

  @override
  String get speakingEndConfirm =>
      'Kết thúc hội thoại này? Bạn sẽ không thể thêm câu trả lời. Các câu đang chờ vẫn tiếp tục được xử lý.';

  @override
  String get speakingEnding => 'Đang kết thúc hội thoại...';

  @override
  String get speakingEvaluationDelayed =>
      'Đang chờ kết quả đánh giá. Vui lòng quay lại sau để xem báo cáo.';

  @override
  String get speakingReportDelayedTitle => 'Báo cáo chưa sẵn sàng';

  @override
  String get speakingReportCheckAgain => 'Kiểm tra lại';

  @override
  String get speakingMicrophoneUnavailable =>
      'Không thể sử dụng micro. Vui lòng thử lại.';

  @override
  String get speakingEndUnconfirmed =>
      'Chưa xác nhận được việc kết thúc hội thoại. Kiểm tra lại trạng thái để tiếp tục.';

  @override
  String get speakingResponseDelayed =>
      'Chưa nhận được phản hồi. Hãy kiểm tra lại trạng thái hoặc rời màn hình để tiếp tục sau.';

  @override
  String get speakingReport => 'Báo cáo hội thoại';

  @override
  String get speakingEvaluating => 'Báo cáo của bạn đang được chuẩn bị.';

  @override
  String get speakingEvaluationFailed => 'Chưa thể tạo báo cáo của bạn.';

  @override
  String get speakingRetrySession => 'Thử xử lý lại hội thoại';

  @override
  String get speakingNotAssessed => 'Chưa đánh giá';

  @override
  String get speakingTaskScore => 'Hoàn thành mục tiêu';

  @override
  String get speakingFluencyScore => 'Điểm lưu loát';

  @override
  String get speakingIntonationScore => 'Điểm ngữ điệu';

  @override
  String get speakingXp => 'XP nhận được';

  @override
  String get speakingStrengths => 'Điểm mạnh';

  @override
  String get speakingWeaknesses => 'Điểm cần cải thiện';

  @override
  String get speakingFeedback => 'Nhận xét';

  @override
  String get speakingCorrections => 'Nhận xét câu trả lời';

  @override
  String get speakingNoCorrections => 'Không có chỉnh sửa được trả về.';

  @override
  String get speakingEvaluationPending => 'Đang chuẩn bị nhận xét.';

  @override
  String get speakingActive => 'Hội thoại chưa hoàn tất';

  @override
  String get speakingActiveEmpty => 'Không có hội thoại chưa hoàn tất.';

  @override
  String get speakingDone => 'Về danh sách tình huống';

  @override
  String get speakingChooseAnother => 'Chọn tình huống khác';

  @override
  String get speakingAbandonConfirm =>
      'Rời hội thoại để chọn tình huống khác? Hội thoại hiện tại sẽ không bị kết thúc hay xóa.';

  @override
  String get speakingWpm => 'Số từ mỗi phút';

  @override
  String get speakingDuration => 'Thời lượng (giây)';

  @override
  String get speakingScenarios => 'Chọn tình huống';

  @override
  String get speakingStart => 'Bắt đầu hội thoại';

  @override
  String get speakingResume => 'Tiếp tục';

  @override
  String get speakingStarting => 'Đang bắt đầu hội thoại...';

  @override
  String get speakingWaiting => 'AI đang phản hồi...';

  @override
  String get speakingProcessing => 'Đang nhận dạng lời nói...';

  @override
  String get speakingProcessingDelayed =>
      'Phản hồi chưa sẵn sàng. Bạn có thể kiểm tra lại hoặc rời phiên và tiếp tục sau.';

  @override
  String get speakingUploading => 'Đang gửi câu trả lời...';

  @override
  String get speakingRecovering => 'Đang khôi phục hội thoại...';

  @override
  String get speakingAudioPending => 'Đang chuẩn bị giọng nói...';

  @override
  String get speakingReady => 'Đến lượt bạn';

  @override
  String get speakingMic => 'Ghi âm câu trả lời';

  @override
  String get speakingPreparing => 'Đang chuẩn bị microphone...';

  @override
  String get speakingListening => 'Đang ghi âm...';

  @override
  String get speakingStop => 'Dừng và gửi';

  @override
  String get speakingCancel => 'Hủy ghi âm';

  @override
  String get speakingDismiss => 'Hủy';

  @override
  String get speakingReplay => 'Nghe lại phản hồi';

  @override
  String get speakingStopAudio => 'Dừng phát';

  @override
  String get speakingCoach => 'Người hướng dẫn';

  @override
  String get speakingYou => 'Bạn';

  @override
  String get speakingRetry => 'Thử lại';

  @override
  String get speakingCheckStatus => 'Kiểm tra trạng thái';

  @override
  String get speakingRetryProcessing => 'Thử xử lý lại';

  @override
  String get speakingRetrying => 'Đang yêu cầu xử lý lại...';

  @override
  String get speakingTurnFailed => 'Không thể xử lý lượt hội thoại này.';

  @override
  String get speakingLoadMore => 'Xem thêm';

  @override
  String get speakingEmpty => 'Chưa có tình huống luyện nói.';

  @override
  String get speakingError =>
      'Chưa thể hoàn tất thao tác. Hội thoại vẫn được giữ lại.';

  @override
  String get speakingAudioUnavailable =>
      'Âm thanh chưa khả dụng. Bạn vẫn có thể đọc phản hồi.';

  @override
  String get speakingPermission =>
      'Cho phép truy cập microphone để ghi âm câu trả lời.';

  @override
  String get speakingSettings => 'Mở cài đặt';

  @override
  String get speakingShort => 'Hãy ghi âm ít nhất một giây trước khi gửi.';

  @override
  String get speakingSilence => 'Chưa ghi nhận được giọng nói. Hãy thử lại.';

  @override
  String get speakingEndQueued =>
      'Đang chờ phản hồi hiện tại hoàn tất để kết thúc hội thoại.';

  @override
  String get speakingImprove => 'Cải thiện';

  @override
  String get speakingImproveSentence => 'Cải thiện câu';

  @override
  String get speakingYouSaid => 'Bạn nói';

  @override
  String get speakingSuggestedPhrase => 'Đề xuất khác';

  @override
  String get speakingFormat => 'Bản ghi chưa hợp lệ. Vui lòng ghi âm lại.';

  @override
  String get speakingSize => 'Bản ghi quá lớn hoặc quá dài.';

  @override
  String get speakingConflict =>
      'Chưa thể xác định câu trả lời an toàn. Hãy khôi phục hội thoại trước khi tiếp tục.';

  @override
  String get speakingQuota =>
      'Bạn đã hết lượt luyện nói. Vui lòng quay lại vào ngày mai.';

  @override
  String get speakingLeaveTitle => 'Bạn thực sự muốn thoát ?';

  @override
  String get speakingLeaveMessage =>
      'Rời để tiếp tục sau; kết thúc để nhận đánh giá nếu đã nói. Bản ghi chưa gửi sẽ bị hủy.';

  @override
  String get speakingStay => 'Tiếp tục luyện tập';

  @override
  String get speakingLeave => 'Rời hội thoại';

  @override
  String get speakingNewResponse => 'Phản hồi mới';

  @override
  String get appName => 'Nexlingo';

  @override
  String get splashTitle => 'Đang chuẩn bị không gian học tập';

  @override
  String get onboardingSkip => 'Bỏ qua';

  @override
  String get onboardingNext => 'Tiếp';

  @override
  String get onboardingGetStarted => 'Bắt đầu';

  @override
  String get appOnboardingWelcomeTitle => 'Chào mừng đến với Nexlingo';

  @override
  String get appOnboardingWelcomeDescription =>
      'Bắt đầu với phần giới thiệu ngắn, sau đó tiếp tục đăng nhập hoặc khôi phục phiên của bạn.';

  @override
  String get appOnboardingStart => 'Bắt đầu';

  @override
  String get onboardingPage1Title => 'Học tiếng Anh theo cách của bạn';

  @override
  String get onboardingPage1Heading => 'Học tiếng Anh';

  @override
  String get onboardingPage1Emphasis => 'theo cách của bạn';

  @override
  String get onboardingPage1Description =>
      'Xây dựng lộ trình học phù hợp với mục tiêu, trình độ và lịch học hằng ngày của bạn.';

  @override
  String get onboardingPage2Title => 'Luyện tập mỗi ngày';

  @override
  String get onboardingPage2Heading => 'Luyện tập';

  @override
  String get onboardingPage2Emphasis => 'mỗi ngày';

  @override
  String get onboardingPage2Description =>
      'Cải thiện nói, phát âm, từ vựng và giao tiếp qua các bài luyện tập thực tế.';

  @override
  String get onboardingPage3Title => 'Luyện tập với phản hồi thông minh';

  @override
  String get onboardingPage3Heading => 'Luyện tập với';

  @override
  String get onboardingPage3Emphasis => 'phản hồi thông minh';

  @override
  String get onboardingPage3Description =>
      'Nhận phản hồi rõ ràng qua các bài luyện tập để biết mình tiến bộ ra sao và nên học gì tiếp theo.';

  @override
  String get onboardingLoadingStatus => 'Đang kiểm tra tiến trình thiết lập';

  @override
  String get onboardingStatusErrorTitle => 'Không thể tải thiết lập ban đầu';

  @override
  String get onboardingCompleting => 'Đang hoàn tất thiết lập';

  @override
  String get accountSetupCongratulationsTitle => 'Bạn đã sẵn sàng bắt đầu';

  @override
  String get accountSetupCongratulationsDescription =>
      'Thiết lập tài khoản đã hoàn tất. Tiếp tục vào Nexlingo.';

  @override
  String get accountSetupStartLearning => 'Bắt đầu học';

  @override
  String get placementLoading => 'Đang chuẩn bị bài kiểm tra đầu vào';

  @override
  String get placementErrorTitle => 'Không thể tiếp tục bài kiểm tra';

  @override
  String get placementTitle => 'Kiểm tra trình độ tiếng Anh';

  @override
  String get placementIntroTitle => 'Kiểm tra trình độ tiếng Anh';

  @override
  String get placementIntroDescription =>
      'Bài kiểm tra ngắn này giúp xác định trình độ hiện tại và chọn lộ trình học phù hợp.';

  @override
  String get placementStartSurvey => 'Bắt đầu khảo sát';

  @override
  String get placementStartTest => 'Bắt đầu kiểm tra trình độ';

  @override
  String get placementSkip => 'Bỏ qua bài kiểm tra';

  @override
  String get placementResumeSurvey => 'Tiếp tục bài kiểm tra';

  @override
  String get placementLogoutTitle => 'Đăng xuất?';

  @override
  String get placementLogoutMessage =>
      'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản này?';

  @override
  String get placementLogoutCancel => 'Hủy';

  @override
  String get placementLogoutConfirm => 'Đăng xuất';

  @override
  String get onboardingUnsupportedTitle => 'Không thể xác định bước thiết lập';

  @override
  String get onboardingUnsupportedMessage =>
      'Phiên đăng nhập vẫn hoạt động, nhưng máy chủ trả về trạng thái thiết lập mà ứng dụng chưa thể diễn giải an toàn.';

  @override
  String onboardingUnsupportedStatusEvidence(
    String nextStep,
    String placementCompleted,
    String goalSurveyCompleted,
    String settingsCompleted,
    String onboardingCompleted,
  ) {
    return 'Trạng thái máy chủ: nextStep=$nextStep; đã hoàn tất bài kiểm tra đầu vào=$placementCompleted; đã hoàn tất khảo sát mục tiêu=$goalSurveyCompleted; đã hoàn tất thiết lập=$settingsCompleted; đã hoàn tất quy trình thiết lập=$onboardingCompleted.';
  }

  @override
  String get onboardingRetry => 'Thử lại';

  @override
  String placementProgress(int current, int total) {
    return 'Câu $current/$total';
  }

  @override
  String get placementListeningCue =>
      'Nghe gợi ý từ máy chủ, sau đó chọn câu trả lời phù hợp nhất.';

  @override
  String get placementAnswerLabel => 'Câu trả lời';

  @override
  String get placementReadingPassage => 'Bài đọc';

  @override
  String get placementReadingChoose =>
      'Đọc đoạn văn, rồi chọn đáp án phù hợp bên dưới.';

  @override
  String get placementReadingEnter =>
      'Đọc đoạn văn, rồi nhập câu trả lời bên dưới.';

  @override
  String get placementAnswerRequired =>
      'Chọn hoặc nhập câu trả lời để tiếp tục.';

  @override
  String get placementSubmitting => 'Đang gửi';

  @override
  String get placementSubmit => 'Gửi câu trả lời';

  @override
  String get placementPronunciationPrompt => 'Ghi âm từ này';

  @override
  String get placementStartRecording => 'Bắt đầu ghi âm';

  @override
  String get placementStopRecording => 'Dừng ghi âm';

  @override
  String get placementRetakeRecording => 'Ghi âm lại';

  @override
  String get placementRecordingRequired =>
      'Ghi âm phát âm của bạn để tiếp tục.';

  @override
  String placementRecordingReady(String duration) {
    return 'Bản ghi đã sẵn sàng ($duration)';
  }

  @override
  String get placementSubmitRecording => 'Gửi bản ghi';

  @override
  String get placementResultTitle => 'Kết quả đầu vào của bạn';

  @override
  String get placementResultSubtitle =>
      'Kết quả được trả về từ dịch vụ kiểm tra.';

  @override
  String placementScoreSummary(int correct, int total) {
    return 'Đúng $correct/$total';
  }

  @override
  String get placementStrengths => 'Điểm mạnh';

  @override
  String get placementWeaknesses => 'Nội dung cần tập trung';

  @override
  String get placementContinueGoal => 'Tiếp tục';

  @override
  String get placementLeaveTitle => 'Tiếp tục bài kiểm tra?';

  @override
  String get placementLeaveMessage =>
      'Tiến trình kiểm tra được quản lý theo tài khoản. Hãy tiếp tục để hoàn tất thiết lập.';

  @override
  String get placementStay => 'Ở lại';

  @override
  String get onboardingGoalTitle => 'Cho biết mục tiêu của bạn';

  @override
  String get onboardingGoalDescription =>
      'Những câu trả lời này giúp máy chủ chuẩn bị lộ trình học.';

  @override
  String get goalLearningPurposeLabel => 'Mục đích học';

  @override
  String get goalSurveyLearningPurposeDailyCommunication =>
      'Giao tiếp hằng ngày';

  @override
  String get goalSurveyLearningPurposeCareer => 'Công việc & sự nghiệp';

  @override
  String get goalSurveyLearningPurposeTravel => 'Du lịch';

  @override
  String get goalSurveyLearningPurposeStudyExam => 'Học tập & thi cử';

  @override
  String get goalSurveyLearningPurposeSelfImprovement => 'Phát triển bản thân';

  @override
  String get goalFocusSkillsLabel => 'Kỹ năng tập trung';

  @override
  String goalFocusSkillsMaxError(int max) {
    return 'Chọn tối đa $max kỹ năng.';
  }

  @override
  String get goalSurveyFocusSkillSpeaking => 'Nói';

  @override
  String get goalSurveyFocusSkillListening => 'Nghe';

  @override
  String get goalSurveyFocusSkillPronunciation => 'Phát âm';

  @override
  String get goalSurveyFocusSkillVocabulary => 'Từ vựng';

  @override
  String get goalSurveyFocusSkillGrammar => 'Ngữ pháp';

  @override
  String get goalSurveyFocusSkillReading => 'Đọc';

  @override
  String get goalSurveyFocusSkillWriting => 'Viết';

  @override
  String get goalEnvironmentLabel => 'Môi trường học ưa thích';

  @override
  String get goalSurveyPreferredEnvironmentMobile =>
      'Học linh hoạt trên điện thoại';

  @override
  String get goalSurveyPreferredEnvironmentGuided =>
      'Học theo lộ trình hướng dẫn';

  @override
  String get goalSurveyPreferredEnvironmentPracticeFirst =>
      'Học chủ yếu qua luyện tập';

  @override
  String get goalSurveyPreferredEnvironmentBalanced => 'Kết hợp cân bằng';

  @override
  String get goalExperienceLabel => 'Kinh nghiệm tiếng Anh trước đây';

  @override
  String get goalSurveyPreviousExperienceBeginner => 'Mới bắt đầu';

  @override
  String get goalSurveyPreviousExperienceBasic =>
      'Đã biết một số kiến thức cơ bản';

  @override
  String get goalSurveyPreviousExperienceIntermediate =>
      'Đã học và có thể giao tiếp cơ bản';

  @override
  String get goalSurveyPreviousExperienceReturning =>
      'Đã từng học nhưng bị gián đoạn';

  @override
  String get goalDailyMinutesLabel => 'Số phút học mỗi ngày (tuỳ chọn)';

  @override
  String goalSurveyDailyMinutesOption(int minutes) {
    return '$minutes phút';
  }

  @override
  String get onboardingGoalSaved => 'Đã lưu mục tiêu học.';

  @override
  String get goalSurveySubmit => 'Tiếp tục';

  @override
  String get onboardingSettingsTitle => 'Chọn mục tiêu hằng ngày';

  @override
  String get onboardingSettingsDescription =>
      'Chọn một mục tiêu XP hằng ngày được máy chủ hỗ trợ.';

  @override
  String get settingsDailyGoalLabel => 'Mục tiêu XP hằng ngày';

  @override
  String dailyGoalXpOption(int goal) {
    return '$goal XP';
  }

  @override
  String get settingsSubmit => 'Hoàn tất thiết lập';

  @override
  String get onboardingSettingsSaved => 'Đã lưu mục tiêu hằng ngày.';

  @override
  String get loginTitle => 'Chào mừng trở lại';

  @override
  String get loginSubtitle => 'Tiếp tục lộ trình học tiếng Anh của bạn.';

  @override
  String get loginHeaderTitle => 'Xin chào!';

  @override
  String get loginHeaderSubtitle =>
      'Chào mừng bạn quay lại với hành trình học tập.';

  @override
  String get loginFormDescription => 'Tiếp tục lộ trình học tiếng Anh của bạn.';

  @override
  String get registerHeaderTitle => 'Bắt đầu học hôm nay';

  @override
  String get registerHeaderSubtitle =>
      'Xây dựng kỹ năng tiếng Anh từng bài một.';

  @override
  String get registerFormDescription =>
      'Tạo tài khoản để bắt đầu hành trình học của bạn.';

  @override
  String get registerSuccessMessage =>
      'Đăng ký thành công. Hãy đăng nhập để tiếp tục.';

  @override
  String get registerFailed =>
      'Đăng ký không thành công. Vui lòng kiểm tra thông tin và thử lại.';

  @override
  String get notificationErrorLabel => 'Lỗi';

  @override
  String get notificationSuccessLabel => 'Thành công';

  @override
  String get notificationWarningLabel => 'Cảnh báo';

  @override
  String get notificationInfoLabel => 'Thông tin';

  @override
  String get premiumTitle => 'NexLingo Premium';

  @override
  String get premiumSubtitle =>
      'Mở khóa toàn bộ lộ trình học, luyện phát âm và nội dung nâng cao.';

  @override
  String get premiumSixMonths => '6 tháng';

  @override
  String get premiumOneYear => '1 năm';

  @override
  String get premiumLifetime => 'Trọn đời';

  @override
  String get premiumFullAccess => 'Truy cập đầy đủ tính năng';

  @override
  String get premiumAdvancedAccess =>
      'Truy cập đầy đủ tính năng và nội dung nâng cao';

  @override
  String get premiumLifetimeAccess =>
      'Truy cập vĩnh viễn. Mua 1 lần - Dùng mãi mãi.';

  @override
  String get premiumPopular => 'Gói phổ biến nhất';

  @override
  String get premiumSupportTitle => 'Bạn cần tư vấn lộ trình học hoặc hỗ trợ?';

  @override
  String get premiumSupportSubtitle => 'NexLingo luôn sẵn sàng giúp bạn!';

  @override
  String get premiumSupportAction => 'Hỗ trợ';

  @override
  String get premiumUpgradeAction => 'Nâng cấp ngay';

  @override
  String get homeUpgradePro => 'Nâng cấp PRO';

  @override
  String get premiumSecurePayment => 'Thanh toán an toàn & bảo mật';

  @override
  String get premiumAnytime => 'Học mọi lúc';

  @override
  String get premiumUnlimited => 'Không giới hạn';

  @override
  String get premiumContent => 'Nội dung';

  @override
  String get premiumExclusive => 'Độc quyền';

  @override
  String get premiumProgress => 'Tiến độ';

  @override
  String get premiumPersonalized => 'Cá nhân hóa';

  @override
  String get showPassword => 'Hiện mật khẩu';

  @override
  String get hidePassword => 'Ẩn mật khẩu';

  @override
  String get dontHaveAccountPrompt => 'Chưa có tài khoản?';

  @override
  String get alreadyHaveAccountPrompt => 'Đã có tài khoản?';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Mật khẩu';

  @override
  String get fullNameLabel => 'Họ và tên';

  @override
  String get confirmPasswordLabel => 'Xác nhận mật khẩu';

  @override
  String get otpLabel => 'Mã xác minh';

  @override
  String get rememberMeLabel => 'Ghi nhớ đăng nhập';

  @override
  String get loginButton => 'Đăng nhập';

  @override
  String get loginInProgress => 'Đang đăng nhập...';

  @override
  String get authOr => 'hoặc';

  @override
  String get loginWithGoogle => 'Tiếp tục với Google';

  @override
  String get oauthSessionExpired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng thử lại.';

  @override
  String get oauthAccountLocked => 'Tài khoản của bạn đã bị khóa.';

  @override
  String get oauthLoginFailed =>
      'Chưa thể đăng nhập với Google. Vui lòng thử lại.';

  @override
  String get oauthNetworkError =>
      'Chưa thể kết nối. Kiểm tra mạng và thử đăng nhập lại.';

  @override
  String get registerButton => 'Tạo tài khoản';

  @override
  String get createAccountPrompt => 'Tạo tài khoản';

  @override
  String get haveAccountPrompt => 'Đã có tài khoản?';

  @override
  String get registrationLegalPrefix => 'Bằng cách tiếp tục, bạn đồng ý với ';

  @override
  String get registrationLegalTerms => 'Điều khoản';

  @override
  String get registrationLegalPrivacy => 'Chính sách';

  @override
  String get registrationLegalJoiner => ' và ';

  @override
  String get registrationLegalSuffix => '.';

  @override
  String get invalidEmail => 'Nhập địa chỉ email hợp lệ.';

  @override
  String get invalidPassword => 'Dùng ít nhất 8 ký tự gồm chữ và số.';

  @override
  String get requiredField => 'Trường này là bắt buộc.';

  @override
  String get passwordRequired => 'Vui lòng nhập mật khẩu.';

  @override
  String get passwordMismatch => 'Mật khẩu không khớp.';

  @override
  String get loginFailed =>
      'Đăng nhập không thành công. Vui lòng kiểm tra thông tin đăng nhập và thử lại.';

  @override
  String get registerTitle => 'Tạo tài khoản';

  @override
  String get registerSubtitle =>
      'Bắt đầu với hồ sơ bảo mật và sẵn sàng kiểm tra đầu vào.';

  @override
  String get otpTitle => 'Xác minh email';

  @override
  String get otpSubtitle =>
      'Kiểm tra email và nhập mã xác thực gồm 6 số để tiếp tục.';

  @override
  String get homeTab => 'Trang chủ';

  @override
  String get learningTab => 'Học';

  @override
  String get progressTab => 'Tiến độ';

  @override
  String get progressOverviewSection => 'Tổng quan';

  @override
  String get progressDetailsSection => 'Chi tiết học tập';

  @override
  String get progressSnapshot => 'Tiến độ của bạn';

  @override
  String get progressLongestStreak => 'Chuỗi ngày dài nhất';

  @override
  String get progressHistorySection => 'Lịch sử luyện tập';

  @override
  String get progressLoadFailure => 'Chưa thể cập nhật tiến độ.';

  @override
  String get progressNoMetrics => 'Chưa có dữ liệu tiến độ.';

  @override
  String get practiceSpeakingDescription => 'Thực hành hội thoại với trợ lý AI';

  @override
  String get profileAccountSection => 'Tài khoản';

  @override
  String get profileGaugeLevel => 'Trình độ CEFR';

  @override
  String get profileAbilityScore => 'Điểm năng lực';

  @override
  String get profileAssessedOn => 'Đánh giá ngày';

  @override
  String get profileRoadmapTitle => 'Lộ trình của bạn';

  @override
  String get profileRoadmapBody =>
      'Học theo lộ trình cá nhân hóa để nâng cao trình độ.';

  @override
  String get profilePremiumHeadline => 'Nâng tầm trải nghiệm học cùng NexLingo';

  @override
  String get profilePremiumSpeaking => 'Luyện nói mỗi ngày';

  @override
  String get profilePremiumPronunciation => 'Đánh giá phát âm';

  @override
  String get profilePremiumPlans => 'Gói học phù hợp với bạn';

  @override
  String get profilePremiumAction => 'Khám phá gói học';

  @override
  String get profileLearningTitle => 'Hồ sơ năng lực';

  @override
  String get profileCurrentLevel => 'Trình độ CEFR hiện tại';

  @override
  String get profileSkillsTitle => 'Kỹ năng của bạn';

  @override
  String get profileLearningFootprint => 'Dấu ấn học tập';

  @override
  String get profileActivityCount => 'Hoạt động học tập';

  @override
  String get profileStreakCount => 'Ngày liên tiếp';

  @override
  String profileAssessmentDate(String date) {
    return 'Đánh giá ngày $date';
  }

  @override
  String get profileUnassessedBody =>
      'Kết quả đánh giá sẽ xuất hiện khi bạn học và luyện tập.';

  @override
  String get profilePlacementAction => 'Kiểm tra đánh giá đầu vào';

  @override
  String get profileLearningPlan => 'Gói học tập';

  @override
  String get profileSupportSection => 'Hỗ trợ & quản lý tài khoản';

  @override
  String get profileApplicationSection => 'Ứng dụng';

  @override
  String get profileSettingsSummary => 'Ngôn ngữ và giao diện';

  @override
  String get profileOtherSection => 'Khác';

  @override
  String get profileTermsOfService => 'Điều khoản sử dụng';

  @override
  String get profilePrivacyPolicy => 'Chính sách bảo mật';

  @override
  String get profileCustomerSupport => 'Hỗ trợ khách hàng';

  @override
  String get profileOpenLinkFailed => 'Không thể mở trang. Vui lòng thử lại.';

  @override
  String get profilePersonalInformation => 'Thông tin cá nhân';

  @override
  String get profileNotProvided => 'Chưa có thông tin';

  @override
  String get practiceTab => 'Luyện tập';

  @override
  String get profileTab => 'Cá nhân';

  @override
  String get settingsTab => 'Cài đặt';

  @override
  String get homeTitle => 'Hôm nay';

  @override
  String homeGreetingWithName(String name) {
    return 'Xin chào, $name';
  }

  @override
  String get homeGenericGreeting => 'Xin chào';

  @override
  String get homePracticePrompt => 'Bạn muốn luyện gì bây giờ?';

  @override
  String get homeHeroEyebrow => 'Phát âm';

  @override
  String get homeHeroTitle => 'Luyện phát âm theo câu';

  @override
  String get homeHeroPromise => 'Ghi âm một câu và nhận phản hồi';

  @override
  String get homeHeroDescription =>
      'Chọn một bài luyện câu, ghi âm và xem phản hồi phát âm.';

  @override
  String get homeSentencePronunciationCta => 'Luyện một câu';

  @override
  String get homeSentencePronunciationSemantics => 'Mở luyện phát âm';

  @override
  String get homeDialogueTitle => 'Luyện hội thoại';

  @override
  String get homeDialogueDescription =>
      'Luyện các lượt nói trong tình huống hội thoại.';

  @override
  String get homeDialogueAction => 'Mở hội thoại';

  @override
  String get homeDialogueSemantics => 'Mở luyện phát âm theo hội thoại';

  @override
  String get homeHistoryTitle => 'Lịch sử phát âm';

  @override
  String get homeHistoryDescription =>
      'Xem lại các lượt đánh giá phát âm trước đây.';

  @override
  String get homeHistoryAction => 'Xem lịch sử phát âm';

  @override
  String get homeHistorySemantics => 'Xem lịch sử phát âm';

  @override
  String get learningTitle => 'Lộ trình học';

  @override
  String get practiceTitle => 'Luyện tập';

  @override
  String get profileTitle => 'Hồ sơ';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsSystemSection => 'Cài đặt hệ thống';

  @override
  String get settingsSupportSection => 'Hỗ trợ';

  @override
  String get settingsManagementSection => 'Quản lý tài khoản';

  @override
  String get changePasswordAction => 'Đổi mật khẩu';

  @override
  String get changePasswordTitle => 'Đổi mật khẩu';

  @override
  String get changePasswordDescription =>
      'Cập nhật mật khẩu cho tài khoản này.';

  @override
  String get currentPasswordLabel => 'Mật khẩu hiện tại';

  @override
  String get newPasswordLabel => 'Mật khẩu mới';

  @override
  String get confirmNewPasswordLabel => 'Xác nhận mật khẩu mới';

  @override
  String get changePasswordButton => 'Cập nhật mật khẩu';

  @override
  String get changePasswordSuccessMessage => 'Đã cập nhật mật khẩu.';

  @override
  String get changePasswordFailed =>
      'Không thể cập nhật mật khẩu. Vui lòng kiểm tra thông tin và thử lại.';

  @override
  String get logoutButton => 'Đăng xuất';

  @override
  String get logoutConfirmationTitle => 'Đăng xuất?';

  @override
  String get logoutConfirmationMessage =>
      'Bạn có chắc chắn muốn đăng xuất khỏi NexLingo không?';

  @override
  String get placementExitAction => 'Thoát';

  @override
  String get placementExitTitle => 'Thoát bài kiểm tra?';

  @override
  String get placementExitMessage =>
      'Tiến trình đã lưu được giữ lại. Bạn có thể tiếp tục câu hỏi hiện tại khi quay lại.';

  @override
  String get placementSubmitFailureTitle => 'Không thể gửi câu trả lời';

  @override
  String get placementSubmitFailureMessage =>
      'Hệ thống đang gặp sự cố khi xử lý câu trả lời. Bạn có thể tiếp tục thử lại hoặc thoát và quay lại sau.';

  @override
  String get placementExitLater => 'Thoát và thử lại sau';

  @override
  String get placementContinueTest => 'Tiếp tục làm bài';

  @override
  String get placementIntroFailureMessage =>
      'Chưa thể thực hiện yêu cầu. Bạn vui lòng thử lại sau một lát.';

  @override
  String get themeTitle => 'Giao diện';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get languageTitle => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Hệ thống';

  @override
  String get languageEnglish => 'Tiếng Anh';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get comingSoon =>
      'Khung module production cho vòng phát triển tiếp theo.';

  @override
  String get sessionExpired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get notFoundTitle => 'Không tìm thấy trang';

  @override
  String get notFoundMessage => 'Trang bạn yêu cầu không tồn tại.';

  @override
  String get pronunciationTitle => 'Phát âm';

  @override
  String get pronunciationPractice => 'Luyện phát âm';

  @override
  String get pronunciationExercises => 'Bài tập phát âm';

  @override
  String get pronunciationExerciseListSubtitle => 'Chọn một câu để luyện tập';

  @override
  String get pronunciationExerciseIntroTitle => 'Luyện phát âm của bạn';

  @override
  String get pronunciationExerciseIntroMessage =>
      'Chọn một câu, ghi âm giọng nói và nhận phản hồi chi tiết.';

  @override
  String get pronunciationExerciseEmptyTitle => 'Không có bài luyện phát âm';

  @override
  String get pronunciationExerciseEmptyMessage =>
      'Các câu luyện mới sẽ sớm được cập nhật.';

  @override
  String get pronunciationExerciseErrorTitle => 'Không thể tải bài luyện';

  @override
  String get pronunciationExerciseErrorMessage =>
      'Vui lòng kiểm tra kết nối và thử lại.';

  @override
  String get selectExercise => 'Chọn bài tập để luyện';

  @override
  String get exerciseFilterDifficulty => 'Lọc theo độ khó';

  @override
  String get exerciseDifficultyAll => 'Tất cả';

  @override
  String get exerciseDifficultyBeginner => 'Cơ bản';

  @override
  String get exerciseDifficultyIntermediate => 'Trung bình';

  @override
  String get exerciseDifficultyAdvanced => 'Nâng cao';

  @override
  String get targetSentence => 'Câu mục tiêu';

  @override
  String get translation => 'Bản dịch';

  @override
  String get listenToReference => 'Nghe mẫu';

  @override
  String get playReference => 'Phát âm thanh mẫu';

  @override
  String get stopAudio => 'Dừng âm thanh';

  @override
  String get startRecording => 'Bắt đầu ghi âm';

  @override
  String get stopRecording => 'Dừng ghi âm';

  @override
  String get recording => 'Đang ghi âm';

  @override
  String get recordingDuration => 'Thời lượng';

  @override
  String get reRecord => 'Ghi lại';

  @override
  String get playRecording => 'Nghe bản ghi';

  @override
  String get discardRecording => 'Xóa bản ghi';

  @override
  String get submitAssessment => 'Gửi đánh giá';

  @override
  String get uploading => 'Đang tải lên';

  @override
  String get uploadProgress => 'Tiến trình tải lên';

  @override
  String get assessmentResultTitle => 'Kết quả đánh giá';

  @override
  String get pronunciationScore => 'Điểm phát âm';

  @override
  String get classificationWrong => 'Cần luyện tập';

  @override
  String get classificationNearlyCorrect => 'Gần đúng';

  @override
  String get classificationCorrect => 'Xuất sắc';

  @override
  String get confidence => 'Độ tin cậy';

  @override
  String get retryExercise => 'Thử lại';

  @override
  String get continueToNext => 'Tiếp tục';

  @override
  String get microphonePermissionRequired => 'Cần quyền truy cập micrô';

  @override
  String get microphonePermissionExplanation =>
      'Để luyện phát âm, chúng tôi cần quyền truy cập micrô để ghi âm giọng nói của bạn.';

  @override
  String get requestPermission => 'Cấp quyền';

  @override
  String get microphonePermissionDenied => 'Quyền micrô bị từ chối';

  @override
  String get microphonePermissionDeniedExplanation =>
      'Bạn đã từ chối quyền micrô. Vui lòng cấp quyền để tiếp tục luyện tập.';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get microphonePermissionPermanentlyDenied => 'Không có quyền micrô';

  @override
  String get microphonePermissionPermanentlyDeniedExplanation =>
      'Quyền micrô đã bị từ chối vĩnh viễn. Vui lòng bật trong cài đặt thiết bị.';

  @override
  String get openSettings => 'Mở cài đặt';

  @override
  String get modelNotReadyTitle => 'Dịch vụ đang chuẩn bị';

  @override
  String get modelNotReadyMessage =>
      'Dịch vụ đánh giá phát âm đang được chuẩn bị. Vui lòng thử lại sau giây lát.';

  @override
  String get retryUpload => 'Thử tải lại';

  @override
  String get errorRecordingFailed => 'Ghi âm thất bại. Vui lòng thử lại.';

  @override
  String get errorPlaybackFailed => 'Phát lại thất bại. Vui lòng thử lại.';

  @override
  String get errorNetworkConnection =>
      'Không có kết nối Internet. Vui lòng kiểm tra lại.';

  @override
  String get errorTimeout => 'Hết thời gian chờ. Vui lòng thử lại.';

  @override
  String get authRequestTimeout =>
      'Hệ thống phản hồi quá lâu. Vui lòng thử lại sau.';

  @override
  String get errorValidation =>
      'Dữ liệu không hợp lệ. Vui lòng kiểm tra bản ghi.';

  @override
  String get errorPayloadTooLarge => 'Bản ghi quá dài. Vui lòng ghi ngắn hơn.';

  @override
  String get errorUnsupportedFormat =>
      'Định dạng âm thanh không được hỗ trợ. Vui lòng thử lại.';

  @override
  String get errorServerError => 'Lỗi máy chủ. Vui lòng thử lại sau.';

  @override
  String get errorUnexpected =>
      'Đã xảy ra lỗi không mong đợi. Vui lòng thử lại.';

  @override
  String get noExercisesAvailable => 'Không có bài tập';

  @override
  String get loadingExercises => 'Đang tải bài tập';

  @override
  String get loadingExercise => 'Đang tải bài tập';

  @override
  String get assessmentHistory => 'Lịch sử đánh giá';

  @override
  String get viewHistory => 'Xem lịch sử';

  @override
  String get attemptDetail => 'Chi tiết lượt đánh giá';

  @override
  String get attemptId => 'Mã lượt đánh giá';

  @override
  String get modelVersion => 'Phiên bản mô hình';

  @override
  String get modelName => 'Tên mô hình';

  @override
  String get dataFreezeVersion => 'Phiên bản dữ liệu';

  @override
  String get scoreMappingVersion => 'Phiên bản quy đổi điểm';

  @override
  String get probabilityWrong => 'Xác suất sai';

  @override
  String get probabilityNearlyCorrect => 'Xác suất gần đúng';

  @override
  String get probabilityCorrect => 'Xác suất đúng';

  @override
  String get cancelUpload => 'Hủy tải lên';

  @override
  String get uploadCancelled => 'Đã hủy tải lên';

  @override
  String get servicePreparing => 'Dịch vụ đang chuẩn bị';

  @override
  String get requestInProgress => 'Đánh giá đang xử lý';

  @override
  String get recoverableAssessmentError => 'Bản ghi của bạn đã được giữ lại.';

  @override
  String get retrySameRecording => 'Thử lại bản ghi này';

  @override
  String get startNewAssessment => 'Bắt đầu đánh giá mới';

  @override
  String get assessmentUnavailable => 'Dịch vụ đánh giá không khả dụng';

  @override
  String get attemptNotFound => 'Không tìm thấy lượt đánh giá.';

  @override
  String get historyEmptyTitle => 'Chưa có lịch sử đánh giá';

  @override
  String get historyEmptyMessage =>
      'Các lượt đánh giá hoàn tất trong môi trường cục bộ này sẽ xuất hiện tại đây.';

  @override
  String get historyOverviewSubtitle =>
      'Xem lại các lượt luyện phát âm gần đây và mở chi tiết.';

  @override
  String get historyTotalAttempts => 'Tổng lượt';

  @override
  String get historyAverageScore => 'Điểm trung bình';

  @override
  String get historyLatestAttempt => 'Lần gần nhất';

  @override
  String get historyLoadMore => 'Tải thêm lịch sử';

  @override
  String historyPageIndicator(int page, int totalPages) {
    return 'Trang $page/$totalPages';
  }

  @override
  String get statusCompleted => 'Hoàn tất';

  @override
  String get statusFailed => 'Thất bại';

  @override
  String get statusProcessing => 'Đang xử lý';

  @override
  String get statusUnknown => 'Trạng thái không xác định';

  @override
  String get failureCode => 'Mã lỗi';

  @override
  String get failureMessage => 'Thông báo lỗi';

  @override
  String get retryable => 'Có thể thử lại';

  @override
  String get completedAt => 'Hoàn tất lúc';

  @override
  String get pronunciationDetailedFeedbackTitle => 'Chi tiết phát âm';

  @override
  String get pronunciationCorrect => 'Đúng';

  @override
  String get pronunciationNearlyCorrect => 'Gần đúng';

  @override
  String get pronunciationWrong => 'Sai';

  @override
  String get pronunciationUnassessed => 'Chưa đánh giá';

  @override
  String get pronunciationStatusHelpTitle => 'Chú giải màu';

  @override
  String get pronunciationStatusHelpTooltip => 'Giải thích màu phát âm';

  @override
  String get pronunciationStatusHelpMessage =>
      'Màu sắc được lấy từ kết quả đánh giá do máy chủ trả về.';

  @override
  String get pronunciationHomeTitle => 'Luyện phát âm';

  @override
  String get pronunciationHomeSubtitle =>
      'Khám phá các âm IPA và chọn nội dung cần luyện.';

  @override
  String get pronunciationHomeIpaLibraryTitle => 'Thư viện IPA';

  @override
  String get pronunciationHomeIpaLibraryDescription =>
      'Khám phá các âm tiếng Anh và ví dụ.';

  @override
  String get pronunciationHomeRulesTitle => 'Quy tắc phát âm';

  @override
  String get pronunciationHomeRulesDescription =>
      'Xem các mẫu âm và hướng dẫn.';

  @override
  String get pronunciationRulesTitle => 'Quy tắc phát âm';

  @override
  String get pronunciationRulesSubtitle => 'Duyệt hướng dẫn phát âm.';

  @override
  String get pronunciationRulesEmptyTitle => 'Chưa có quy tắc phát âm';

  @override
  String get pronunciationRulesEmptyMessage =>
      'Thử danh mục khác hoặc tải lại danh sách quy tắc.';

  @override
  String get pronunciationRulesErrorTitle => 'Không thể tải quy tắc phát âm';

  @override
  String get pronunciationRuleDetailErrorTitle =>
      'Không thể tải quy tắc phát âm';

  @override
  String get pronunciationRuleDetailTitle => 'Chi tiết quy tắc';

  @override
  String get pronunciationRuleInvalidRouteTitle =>
      'Quy tắc phát âm không khả dụng';

  @override
  String get pronunciationRuleExamplesTitle => 'Ví dụ';

  @override
  String get pronunciationRuleCategoryOther => 'Khác';

  @override
  String get pronunciationRuleCategoryWordStress => 'Trọng âm từ';

  @override
  String get pronunciationRuleCategoryLinkingSounds => 'Nối âm';

  @override
  String get pronunciationRuleCategoryEndingSounds => 'Âm cuối';

  @override
  String get pronunciationRuleCategoryConsonantClusters => 'Cụm phụ âm';

  @override
  String get pronunciationRuleCategoryIntonation => 'Ngữ điệu';

  @override
  String get pronunciationHomeMinimalPairsTitle => 'Cặp tối thiểu';

  @override
  String get pronunciationHomeMinimalPairsDescription =>
      'So sánh các âm trong những từ tương tự.';

  @override
  String get minimalPairsTitle => 'Cặp tối thiểu';

  @override
  String get minimalPairsSubtitle =>
      'So sánh các từ tương tự qua những âm IPA khác nhau.';

  @override
  String get minimalPairsEmptyTitle => 'Chưa có cặp tối thiểu';

  @override
  String get minimalPairsEmptyMessage =>
      'Các cặp tối thiểu từ dịch vụ phát âm sẽ xuất hiện tại đây.';

  @override
  String get minimalPairsErrorTitle => 'Không thể tải cặp tối thiểu';

  @override
  String get minimalPairsListenFirst => 'Nghe từ 1';

  @override
  String get minimalPairsListenSecond => 'Nghe từ 2';

  @override
  String get pronunciationHomeMasteryTitle => 'Mức thành thạo';

  @override
  String get pronunciationHomeMasteryDescription =>
      'Xem trạng thái phát âm do máy chủ cung cấp.';

  @override
  String get ipaMasteryTitle => 'Mức thành thạo';

  @override
  String get ipaMasteryOverview => 'Tổng quan phát âm';

  @override
  String get ipaMasterySubtitle =>
      'Trạng thái thành thạo IPA do máy chủ cung cấp.';

  @override
  String get ipaMasteryErrorTitle => 'Không thể tải mức thành thạo';

  @override
  String get ipaMasteryTotalPhonemes => 'Tổng âm vị';

  @override
  String get ipaMasteryMastered => 'Đã thành thạo';

  @override
  String get ipaMasteryLearning => 'Đang học';

  @override
  String get ipaMasteryNeedsPractice => 'Cần luyện tập';

  @override
  String get ipaMasteryUnlearned => 'Chưa học';

  @override
  String get ipaMasteryOverallPercent => 'Tổng thể';

  @override
  String get ipaMasteryPhonemeDetails => 'Chi tiết từng âm';

  @override
  String get ipaMasteryUnknownStatus => 'Trạng thái không xác định';

  @override
  String get ipaMasteryOpenDetail => 'Mở chi tiết';

  @override
  String ipaMasteryAverageScore(String value) {
    return 'Trung bình $value';
  }

  @override
  String ipaMasteryMaxScore(String value) {
    return 'Cao nhất $value';
  }

  @override
  String ipaMasteryPracticeCount(int count) {
    return 'Lượt luyện $count';
  }

  @override
  String get pronunciationHomeBookmarksTitle => 'Đã lưu';

  @override
  String get pronunciationHomeBookmarksDescription =>
      'Quay lại các âm IPA đã lưu.';

  @override
  String get ipaBookmarksTitle => 'Đã lưu';

  @override
  String get ipaBookmarksEmptyTitle => 'Chưa lưu âm IPA nào';

  @override
  String get ipaBookmarksEmptyMessage =>
      'Hãy lưu âm IPA từ thư viện để quay lại nhanh tại đây.';

  @override
  String get ipaBookmarksBrowseLibraryAction => 'Duyệt thư viện IPA';

  @override
  String get ipaBookmarkAdd => 'Lưu âm IPA';

  @override
  String get ipaBookmarkRemove => 'Bỏ lưu âm IPA';

  @override
  String get ipaBookmarkActionFailed =>
      'Không thể cập nhật dấu lưu. Vui lòng thử lại.';

  @override
  String get pronunciationDialogueBlockedProductNote =>
      'Luyện phát âm theo hội thoại tạm thời chưa khả dụng.';

  @override
  String get practicePronunciationLearningTitle => 'Luyện phát âm';

  @override
  String get practicePronunciationLearningDescription =>
      'Khám phá các âm IPA, quy tắc, cặp tối thiểu, mức thành thạo và nội dung đã lưu.';

  @override
  String get practicePronunciationLearningAction => 'Mở luyện phát âm';

  @override
  String get ipaLibraryTitle => 'Thư viện IPA';

  @override
  String get ipaLibrarySubtitle =>
      'Duyệt âm IPA, lọc theo loại và mở chi tiết để luyện tập.';

  @override
  String get ipaLibraryEmptyTitle => 'Chưa có âm IPA';

  @override
  String get ipaLibraryEmptyMessage => 'Thử bộ lọc khác hoặc tải lại thư viện.';

  @override
  String get ipaLibraryErrorTitle => 'Không thể tải thư viện IPA';

  @override
  String get ipaLibraryFilterAll => 'Tất cả';

  @override
  String get ipaLibraryFilterVowelMono => 'Nguyên âm đơn';

  @override
  String get ipaLibraryFilterVowelDiph => 'Nguyên âm đôi';

  @override
  String get ipaLibraryFilterConsonant => 'Phụ âm';

  @override
  String get ipaLibraryFilterSpecial => 'Âm đặc biệt';

  @override
  String get ipaLibraryFilterCommonErrors => 'Lỗi tiếng Việt thường gặp';

  @override
  String get ipaLibraryTypeOther => 'Khác/Tương lai';

  @override
  String get ipaPhonemeCommonVietnameseError => 'Lỗi tiếng Việt thường gặp';

  @override
  String ipaPhonemeOpenDetailSemantics(String symbol) {
    return 'Mở chi tiết cho $symbol';
  }

  @override
  String get ipaDetailTitle => 'Chi tiết IPA';

  @override
  String get ipaDetailExamplesTitle => 'Ví dụ';

  @override
  String get ipaDetailHistoryTitle => 'Luyện gần đây';

  @override
  String get ipaDetailHistoryAction => 'Xem lịch sử';

  @override
  String get ipaDetailPracticeExampleAction => 'Luyện tập';

  @override
  String get ipaDetailNoExamplesTitle => 'Chưa có ví dụ';

  @override
  String get ipaDetailNoExamplesMessage => 'Âm này chưa có ví dụ luyện tập.';

  @override
  String get ipaDetailOptionalMediaUnavailable =>
      'Chưa có phương tiện bổ sung cho âm này.';

  @override
  String get ipaDetailHistoryError => 'Không thể tải lịch sử gần đây.';

  @override
  String get ipaDetailInvalidRouteTitle => 'Không tìm thấy âm IPA';

  @override
  String get ipaDetailInvalidRouteMessage =>
      'Liên kết âm IPA này không hợp lệ.';

  @override
  String get ipaHistoryTitle => 'Lịch sử IPA';

  @override
  String get ipaHistoryEmptyTitle => 'Chưa có lịch sử luyện tập';

  @override
  String get ipaHistoryEmptyMessage =>
      'Kết quả luyện tập cho âm IPA này sẽ xuất hiện tại đây.';

  @override
  String get ipaHistoryBackToDetail => 'Quay lại chi tiết IPA';

  @override
  String get ipaHistoryErrorTitle => 'Không thể tải lịch sử IPA';

  @override
  String get ipaHistoryStressCorrect => 'Trọng âm đúng';

  @override
  String get ipaHistoryStressNeedsPractice => 'Trọng âm cần luyện thêm';

  @override
  String ipaHistoryPracticedAt(String date) {
    return 'Luyện lúc $date';
  }

  @override
  String get ipaPracticeTitle => 'Luyện IPA';

  @override
  String get ipaPracticeLoadingTarget => 'Đang tải mục tiêu luyện tập';

  @override
  String get ipaPracticeTargetUnavailableTitle => 'Không có mục tiêu luyện tập';

  @override
  String get ipaPracticeTargetUnavailableMessage =>
      'Không thể tải mục tiêu luyện tập này.';

  @override
  String get ipaPracticeInvalidRouteMessage =>
      'Liên kết luyện tập này không hợp lệ.';

  @override
  String get ipaPracticeTargetMismatchMessage =>
      'Ví dụ này không có sẵn cho âm IPA này.';

  @override
  String get ipaPracticeReadyTitle => 'Đọc ví dụ này';

  @override
  String get ipaPracticeReadyMessage => 'Ghi âm phần đọc từ ví dụ của bạn.';

  @override
  String get ipaPracticePhonemeLabel => 'Âm IPA';

  @override
  String ipaPracticePhonemeFallback(int phonemeId) {
    return 'Âm #$phonemeId';
  }

  @override
  String get ipaPracticeExampleLabel => 'Từ ví dụ';

  @override
  String ipaPracticeExampleFallback(int exampleWordId) {
    return 'Ví dụ #$exampleWordId';
  }

  @override
  String get ipaPracticeRecordedTitle => 'Bản ghi đã sẵn sàng';

  @override
  String ipaPracticeRecordedDuration(String duration) {
    return 'Đã ghi $duration';
  }

  @override
  String get ipaPracticePlayRecording => 'Phát bản ghi';

  @override
  String get ipaPracticePlayShort => 'Phát';

  @override
  String get ipaPracticeStopShort => 'Dừng';

  @override
  String get ipaPracticeRedoShort => 'Ghi lại';

  @override
  String get ipaPracticeSendShort => 'Gửi';

  @override
  String get ipaPracticeSubmit => 'Gửi bản ghi';

  @override
  String get ipaPracticeSubmitting => 'Đang gửi bản ghi';

  @override
  String get ipaPracticeResultTitle => 'Kết quả luyện tập';

  @override
  String get ipaPracticeOverallScore => 'Điểm tổng thể';

  @override
  String get ipaPracticeFluencyScore => 'Điểm độ trôi chảy';

  @override
  String get ipaPracticeCompletenessScore => 'Điểm độ đầy đủ';

  @override
  String get ipaPracticeStressCorrect => 'Trọng âm đúng';

  @override
  String get ipaPracticeStressNeedsWork => 'Trọng âm cần luyện thêm';

  @override
  String get ipaPracticePhonemeScores => 'Điểm âm vị';

  @override
  String get ipaPracticeAgain => 'Luyện lại';

  @override
  String get ipaPracticeDone => 'Xong';

  @override
  String get ipaPracticeUploadFailed =>
      'Tải lên không thành công. Bản ghi của bạn đã được giữ lại.';

  @override
  String get ipaPracticeInvalidRecording => 'Hãy ghi lại trước khi gửi.';

  @override
  String get ipaPracticeDiscardDialogTitle => 'Bỏ bản ghi?';

  @override
  String get ipaPracticeDiscardDialogMessage =>
      'Rời khỏi màn hình bây giờ sẽ bỏ bản ghi này.';

  @override
  String get ipaPracticeDiscardDialogKeep => 'Tiếp tục luyện';

  @override
  String get ipaPracticeDiscardDialogDiscard => 'Bỏ';

  @override
  String get ipaAudioPlayMaleSample => 'Giọng Mỹ (US)';

  @override
  String get ipaAudioPlayFemaleSample => 'Giọng Anh (UK)';

  @override
  String get ipaAudioPlayExample => 'Nghe ví dụ';

  @override
  String get ipaAudioUnavailable => 'Không có âm thanh';

  @override
  String get pronunciationDetailedUnavailable =>
      'Không thể phân tích chi tiết lần ghi âm này.';

  @override
  String get pronunciationOverallStillAvailable =>
      'Điểm tổng thể vẫn được giữ lại.';

  @override
  String get pronunciationWordScore => 'Điểm từ';

  @override
  String get pronunciationWordStatus => 'Trạng thái từ';

  @override
  String get pronunciationAlignmentConfidence => 'Độ tin cậy căn chỉnh';

  @override
  String get pronunciationTechnicalDetails => 'Chi tiết kỹ thuật';

  @override
  String get pronunciationDetailedAvailable => 'Có phân tích chi tiết';

  @override
  String get pronunciationDetailedNotAvailable => 'Chưa có phân tích chi tiết';

  @override
  String get pronunciationPhonemeDetails => 'Chi tiết âm vị';

  @override
  String get pronunciationOverallResult => 'Kết quả tổng thể';

  @override
  String get contentMatched => 'Đã đọc đúng nội dung';

  @override
  String get contentPartiallyMatched => 'Nội dung chưa đầy đủ';

  @override
  String get contentMismatched => 'Đọc sai câu mục tiêu';

  @override
  String get contentUnverifiable => 'Không thể xác minh nội dung';

  @override
  String get contentPartialWarning =>
      'Bạn chưa đọc đầy đủ câu mục tiêu. Một số phần đã được chấm, nhưng điểm đã bị giới hạn.';

  @override
  String get contentMismatchWarning =>
      'Bạn đã đọc sai câu mục tiêu. Hãy đọc lại đúng câu được hiển thị.';

  @override
  String get contentUnverifiableWarning =>
      'Không thể nhận diện rõ nội dung bản ghi. Hãy ghi âm lại trong môi trường yên tĩnh.';

  @override
  String get recognizedSentence => 'Hệ thống nhận diện';

  @override
  String get scoreStatusLabel => 'Trạng thái điểm';

  @override
  String get rawPronunciationScore => 'Điểm phát âm gốc';

  @override
  String get finalScore => 'Điểm cuối';

  @override
  String get scoreValid => 'Điểm hợp lệ';

  @override
  String get contentMatchVersion => 'Phiên bản xác minh nội dung';

  @override
  String get asrConfidence => 'Độ tin cậy ASR';

  @override
  String get wordErrorRate => 'Tỷ lệ lỗi từ';

  @override
  String get targetWordCoverage => 'Độ phủ câu mục tiêu';

  @override
  String get missingWords => 'Từ bỏ sót';

  @override
  String get substitutedWords => 'Từ thay thế';

  @override
  String get extraWords => 'Từ đọc thêm';

  @override
  String get detailedFeedbackVersion => 'Phiên bản phân tích chi tiết';

  @override
  String get detailedStatusThresholdVersion => 'Phiên bản ngưỡng chi tiết';

  @override
  String get alignmentStatus => 'Trạng thái căn chỉnh';

  @override
  String get alignmentModelName => 'Mô hình căn chỉnh';

  @override
  String get alignmentModelVersion => 'Phiên bản mô hình căn chỉnh';

  @override
  String get createdAt => 'Tạo lúc';

  @override
  String get audioQualityStatusLabel => 'Chất lượng âm thanh';

  @override
  String get audioQualityVersion => 'Phiên bản kiểm tra âm thanh';

  @override
  String get audioQualityValidSpeech => 'Giọng nói hợp lệ';

  @override
  String get audioQualityTooShort => 'Bản ghi quá ngắn';

  @override
  String get audioQualitySilence => 'Im lặng';

  @override
  String get audioQualityLowVolume => 'Âm lượng thấp';

  @override
  String get audioQualityInsufficientSpeech => 'Không đủ giọng nói';

  @override
  String get audioQualityInvalidAudio => 'Âm thanh không hợp lệ';

  @override
  String get audioQualityRetryMessage =>
      'Không phát hiện giọng nói rõ ràng trong bản ghi. Vui lòng ghi âm lại trong môi trường yên tĩnh.';

  @override
  String get audioQualityTooShortMessage =>
      'Bản ghi quá ngắn để đánh giá. Vui lòng đọc đầy đủ câu.';

  @override
  String get audioQualityLowVolumeMessage =>
      'Âm lượng bản ghi quá thấp. Vui lòng đưa mic gần hơn và thử lại.';

  @override
  String get audioQualityInvalidAudioMessage =>
      'Không thể đọc bản ghi. Vui lòng ghi âm lại.';

  @override
  String get audioDuration => 'Thời lượng âm thanh';

  @override
  String get audioPeakAmplitude => 'Đỉnh biên độ';

  @override
  String get audioRmsEnergy => 'Năng lượng RMS';

  @override
  String get audioNonSilentFrameRatio => 'Khung không im lặng';

  @override
  String get audioDetectedSpeechRatio => 'Tỷ lệ giọng nói';

  @override
  String get audioSpeechDetected => 'Phát hiện giọng nói';

  @override
  String get vocabTitle => 'Từ vựng';

  @override
  String get vocabReviewToday => 'Ôn tập hôm nay';

  @override
  String get vocabReviewNow => 'Ôn tập ngay';

  @override
  String get vocabReviewClear => 'Chưa có từ cần ôn';

  @override
  String get vocabContinueLearning => 'Tiếp tục học';

  @override
  String get vocabLearnWords => 'Học từ vựng';

  @override
  String get vocabLearnByTopic => 'Học theo chủ đề';

  @override
  String get vocabAllTopics => 'Tất cả chủ đề';

  @override
  String get vocabBrowseWords => 'Khám phá từ vựng';

  @override
  String get vocabQuickPractice => 'Luyện tập nhanh';

  @override
  String get vocabProgress => 'Tiến độ từ vựng';

  @override
  String get vocabHistory => 'Lịch sử trò chơi';

  @override
  String get vocabTotal => 'Từ đã học';

  @override
  String get vocabNew => 'Chưa học';

  @override
  String get vocabLearning => 'Đang học';

  @override
  String get vocabReviewing => 'Đang ôn';

  @override
  String get vocabMastered => 'Đã nắm vững';

  @override
  String get vocabUnknownStatus => 'Chưa có trạng thái';

  @override
  String get vocabDue => 'Đến hạn ôn';

  @override
  String get vocabXp => 'XP';

  @override
  String get vocabStreak => 'Chuỗi ngày';

  @override
  String get vocabSearch => 'Tìm từ vựng';

  @override
  String get vocabSearchTopics => 'Tìm chủ đề';

  @override
  String get vocabClearSearch => 'Xóa tìm kiếm';

  @override
  String get vocabAllLevels => 'Tất cả';

  @override
  String get vocabLevelFilter => 'Lọc theo trình độ';

  @override
  String get vocabAllStatuses => 'Tất cả';

  @override
  String get vocabDueOnly => 'Chỉ từ đến hạn';

  @override
  String get vocabLoadMore => 'Xem thêm';

  @override
  String get vocabRefresh => 'Làm mới';

  @override
  String get vocabRetry => 'Thử lại';

  @override
  String get vocabLoadError => 'Chưa thể tải nội dung. Vui lòng thử lại.';

  @override
  String get vocabSubmitError =>
      'Câu trả lời chưa được xác nhận. Thử gửi lại để tiếp tục.';

  @override
  String get vocabAudioError => 'Chưa thể phát âm thanh. Vui lòng thử lại.';

  @override
  String get vocabAudioUnavailable => 'Chưa có âm thanh';

  @override
  String get vocabImageUnavailable => 'Chưa có hình ảnh';

  @override
  String get vocabEmptyTopics => 'Chưa có chủ đề từ vựng.';

  @override
  String get vocabEmptyWords => 'Không tìm thấy từ phù hợp.';

  @override
  String get vocabEmptyProgress => 'Bạn chưa bắt đầu học từ nào.';

  @override
  String get vocabEmptyHistory => 'Chưa có kết quả trò chơi.';

  @override
  String get vocabHistoryEmptyMessage =>
      'Bắt đầu một trò chơi để luyện từ vựng và theo dõi kết quả của bạn.';

  @override
  String get vocabPlayNow => 'Chơi ngay';

  @override
  String get vocabHistoryErrorTitle => 'Không thể tải lịch sử trò chơi';

  @override
  String get vocabHistoryErrorMessage =>
      'Đã xảy ra sự cố khi tải dữ liệu. Vui lòng thử lại.';

  @override
  String get vocabHistoryRecordedResults => 'Kết quả đã ghi nhận';

  @override
  String get vocabHistoryLoadedResults => 'Kết quả đã tải';

  @override
  String vocabGameScore(int score) {
    return 'Điểm: $score';
  }

  @override
  String get vocabEmptyReview => 'Bạn đã ôn hết từ đến hạn';

  @override
  String get vocabLearnNewWords => 'Học từ mới';

  @override
  String get vocabStudyAgain => 'Học lại';

  @override
  String vocabReviewedCount(int count) {
    return 'Bạn đã ôn $count từ';
  }

  @override
  String vocabReviewDueCount(int count) {
    return 'Ôn $count từ đến hạn';
  }

  @override
  String get vocabRecallPrompt => 'Bạn còn nhớ nghĩa của từ này không?';

  @override
  String get vocabRecallInput => 'Nhập câu trả lời';

  @override
  String get vocabCheckRecall => 'Kiểm tra';

  @override
  String get vocabProgressMissing =>
      'Không tìm thấy tiến trình học của từ này (8005). Đánh giá chưa được lưu.';

  @override
  String vocabUnconfirmedRating(String rating) {
    return 'Đánh giá trước chưa được xác nhận. Bấm lại \"$rating\" để tránh ghi nhận hai lần.';
  }

  @override
  String get vocabRateRecall => 'Bạn nhớ từ này đến mức nào?';

  @override
  String vocabReviewInterval(int days) {
    return 'Ôn lại sau $days ngày';
  }

  @override
  String get vocabEmptyGame =>
      'Chưa đủ từ vựng phù hợp để bắt đầu trò chơi này.';

  @override
  String get vocabNotFound => 'Từ vựng này hiện không có sẵn.';

  @override
  String get vocabExamples => 'Trong câu ví dụ';

  @override
  String get vocabDetailTitle => 'Chi tiết từ vựng';

  @override
  String get vocabCollocations => 'Cụm từ thường gặp';

  @override
  String get vocabNuance => 'Lưu ý cách dùng';

  @override
  String get vocabDialogue => 'Trong hội thoại';

  @override
  String get vocabShowMore => 'Xem thêm';

  @override
  String get vocabShowLess => 'Thu gọn';

  @override
  String get vocabPracticeWord => 'Luyện tập từ này';

  @override
  String get vocabFlashcards => 'Thẻ từ vựng';

  @override
  String get vocabReviewFlashcards => 'Học bằng thẻ từ';

  @override
  String get vocabAudioUs => 'Phát âm giọng Mỹ';

  @override
  String get vocabAudioUk => 'Phát âm giọng Anh';

  @override
  String get vocabPlay => 'Nghe phát âm';

  @override
  String get vocabReplay => 'Nghe lại';

  @override
  String get vocabStopAudio => 'Dừng âm thanh';

  @override
  String get vocabReveal => 'Xem đáp án';

  @override
  String get vocabFlipHint => 'Chạm vào thẻ để lật';

  @override
  String get vocabFlipBackHint => 'Chạm để lật lại';

  @override
  String get vocabFlipFrontSemantics => 'Thẻ từ vựng. Chạm để xem nghĩa';

  @override
  String get vocabFlipBackSemantics =>
      'Nghĩa của từ. Chạm để quay lại mặt trước';

  @override
  String get vocabNext => 'Tiếp theo';

  @override
  String get vocabPrevious => 'Trước';

  @override
  String get vocabDone => 'Hoàn tất';

  @override
  String get vocabClose => 'Đóng';

  @override
  String get vocabStart => 'Bắt đầu';

  @override
  String get vocabAgain => 'Chưa nhớ';

  @override
  String get vocabHard => 'Khó';

  @override
  String get vocabFair => 'Tạm nhớ';

  @override
  String get vocabGood => 'Nhớ';

  @override
  String get vocabEasy => 'Rất dễ';

  @override
  String get vocabReviewTitle => 'Ôn tập từ vựng';

  @override
  String get vocabSessionComplete => 'Hoàn thành lượt học';

  @override
  String get vocabResultTitle => 'Kết quả lượt học';

  @override
  String get vocabSessionEncouragement =>
      'Thêm một lượt luyện tập, thêm một bước tiến.';

  @override
  String get vocabReviewBatchComplete => 'Đã ôn xong lượt này';

  @override
  String get vocabCheckMoreReviews => 'Kiểm tra từ cần ôn tiếp';

  @override
  String get vocabPlayAgain => 'Chơi lại';

  @override
  String get vocabBackToVocabulary => 'Về từ vựng';

  @override
  String get vocabBackToGames => 'Về trò chơi';

  @override
  String get vocabCorrect => 'Chính xác!';

  @override
  String get miniGameGreat => 'Tuyệt lắm!';

  @override
  String get miniGameNextTry => 'Thử câu tiếp nhé!';

  @override
  String get miniGameKeepGoing => 'Cố lên nhé!';

  @override
  String get miniGameInfo => 'Thông tin từ';

  @override
  String get miniGameYourWord => 'Từ của bạn';

  @override
  String miniGameCorrectCount(int count) {
    return '$count câu đúng';
  }

  @override
  String get miniGameLetters => 'Các chữ cái';

  @override
  String get miniGameReady => 'Cùng chơi nào!';

  @override
  String miniGameWinStreak(int count) {
    return 'Đúng $count câu!';
  }

  @override
  String get miniGameTryAgain => 'Bình tĩnh thử lại nhé.';

  @override
  String miniGameLetterSlot(int position) {
    return 'Vị trí chữ cái $position';
  }

  @override
  String get vocabIncorrect => 'Chưa đúng';

  @override
  String get vocabCorrectAnswer => 'Đáp án đúng';

  @override
  String get vocabCheckAnswer => 'Kiểm tra đáp án';

  @override
  String get vocabReset => 'Xếp lại';

  @override
  String get vocabGames => 'Trò chơi từ vựng';

  @override
  String get vocabListenChoose => 'Nghe và chọn';

  @override
  String get vocabListenChooseDescription => 'Chọn từ bạn nghe được.';

  @override
  String get vocabWordScramble => 'Xếp chữ';

  @override
  String get vocabWordScrambleDescription => 'Xếp các chữ cái thành từ.';

  @override
  String get vocabFillContext => 'Điền từ vào câu';

  @override
  String get vocabFillContextDescription => 'Chọn từ phù hợp với câu.';

  @override
  String get vocabMatchingFlash => 'Ghép nghĩa';

  @override
  String get vocabMatchingFlashDescription => 'Ghép từ với nghĩa phù hợp.';

  @override
  String get vocabWordColumn => 'Từ';

  @override
  String get vocabMeaningColumn => 'Nghĩa';

  @override
  String get vocabMatched => 'Đã ghép';

  @override
  String get vocabSelected => 'Đã chọn';

  @override
  String get vocabSubmitting => 'Đang lưu câu trả lời';

  @override
  String get vocabSaved => 'Đã lưu câu trả lời';

  @override
  String get vocabXpEarned => 'XP nhận được';

  @override
  String get vocabAccuracy => 'Câu trả lời đúng';

  @override
  String get vocabDuration => 'Thời gian luyện';

  @override
  String get vocabLevelUp => 'Bạn đã lên cấp!';

  @override
  String get vocabLevelUpMessage => 'Bạn đã đạt cấp độ học tập mới.';

  @override
  String get vocabExitTitle => 'Rời lượt học này?';

  @override
  String get vocabExitMessage =>
      'Các câu trả lời đã lưu vẫn được giữ. Câu chưa làm sẽ không được gửi.';

  @override
  String get vocabStay => 'Tiếp tục luyện';

  @override
  String get vocabLeave => 'Rời lượt học';

  @override
  String get vocabPendingExitMessage =>
      'Một câu trả lời đang chờ xác nhận. Bạn có thể thử gửi lại hoặc rời lượt học và kiểm tra tiến trình sau.';

  @override
  String get vocabFilters => 'Bộ lọc';

  @override
  String get vocabNextReview => 'Lần ôn tiếp theo';

  @override
  String get vocabNoDefinition => 'Chưa có nghĩa';

  @override
  String vocabSessionProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String vocabDueCount(int count) {
    return '$count từ đến hạn ôn';
  }

  @override
  String vocabWordCount(int count) {
    return '$count từ';
  }

  @override
  String vocabAnswerCount(int count) {
    return '$count câu trả lời';
  }

  @override
  String vocabMasteryCount(int mastered, int total) {
    return '$mastered / $total từ đã thành thạo';
  }

  @override
  String vocabPlayWord(String word) {
    return 'Nghe phát âm từ $word';
  }

  @override
  String vocabEarnedXp(int count) {
    return '+$count XP';
  }

  @override
  String vocabStreakDays(int count) {
    return 'Chuỗi $count ngày';
  }

  @override
  String vocabSeconds(int count) {
    return '$count giây';
  }

  @override
  String vocabSelectLetter(String letter) {
    return 'Chọn chữ $letter';
  }

  @override
  String vocabRemoveLetter(String letter) {
    return 'Trả lại chữ $letter';
  }

  @override
  String get miniGameBackspace => 'Xóa lùi một ký tự';

  @override
  String get roadmapTab => 'Lộ trình';

  @override
  String get profileNavigationTab => 'Hồ sơ';

  @override
  String get roadmapTitle => 'Lộ trình cá nhân hóa';

  @override
  String get roadmapPathTitle => 'Lộ trình';

  @override
  String get roadmapYourGoal => 'Mục tiêu của bạn';

  @override
  String roadmapSummaryCompletion(String percent) {
    return '$percent% hoàn thành';
  }

  @override
  String roadmapSummaryModules(int completed, int total) {
    return '$completed / $total học phần';
  }

  @override
  String roadmapJourneyLevels(String current, String target) {
    return 'Hành trình cá nhân hóa từ $current lên $target';
  }

  @override
  String roadmapModulesCompleted(int completed, int total) {
    return '$completed / $total học phần hoàn thành';
  }

  @override
  String roadmapPreviousStageRequired(int stage) {
    return 'Hoàn thành chặng $stage để mở khóa.';
  }

  @override
  String get roadmapReturnCurrent => 'Về chặng hiện tại';

  @override
  String get roadmapPathFinalTitle => 'Đánh giá cuối lộ trình';

  @override
  String get roadmapSubtitle => 'Học đúng trình độ, tiến bộ mỗi ngày';

  @override
  String get roadmapLevelDescription =>
      'Tiếp tục hoàn thành các bài học để nâng cấp độ.';

  @override
  String roadmapLesson(int number) {
    return 'Bài $number';
  }

  @override
  String roadmapLevel(String level) {
    return 'Cấp độ $level';
  }

  @override
  String get roadmapOverallProgress => 'Tổng tiến độ';

  @override
  String roadmapDay(int day) {
    return 'Ngày $day';
  }

  @override
  String roadmapWeek(int week) {
    return 'Chặng $week';
  }

  @override
  String get roadmapUpcoming => 'Sắp tới';

  @override
  String roadmapUpcomingWeek(int week) {
    return 'Chặng $week · Sắp tới';
  }

  @override
  String roadmapCurrentWeek(int week) {
    return 'Chặng $week · Đang học';
  }

  @override
  String get roadmapMilestone => 'Cột mốc';

  @override
  String get roadmapCompleted => 'Hoàn thành';

  @override
  String get roadmapAvailable => 'Sẵn sàng';

  @override
  String get roadmapLocked => 'Chưa mở';

  @override
  String get roadmapUnavailable => 'Chưa khả dụng';

  @override
  String get roadmapContinue => 'Tiếp tục';

  @override
  String get roadmapEmptyTitle => 'Chưa có lộ trình';

  @override
  String get roadmapEmptyBody => 'Lộ trình học của bạn chưa sẵn sàng.';

  @override
  String get roadmapErrorTitle => 'Không thể tải lộ trình';

  @override
  String get roadmapErrorBody =>
      'Đã xảy ra sự cố khi tải lộ trình học của bạn.';

  @override
  String get roadmapModule => 'Nội dung học';

  @override
  String roadmapVocabularyCount(int count) {
    return '$count từ vựng';
  }

  @override
  String roadmapPronunciationCount(int count) {
    return '$count nội dung luyện phát âm';
  }

  @override
  String roadmapSpeakingCount(int count) {
    return '$count bài luyện nói';
  }

  @override
  String roadmapDoneCount(int done, int total) {
    return '$done / $total đã hoàn thành';
  }

  @override
  String get roadmapExpeditionBadge => 'HÀNH TRÌNH CHINH PHỤC';

  @override
  String roadmapNextObjective(String title) {
    return 'Điểm đến tiếp theo: $title';
  }

  @override
  String roadmapModulesProgress(int completed, int total) {
    return '$completed/$total bài học';
  }

  @override
  String roadmapStageLabel(int stage) {
    return 'Chặng $stage';
  }

  @override
  String roadmapStageRestStop(int stage) {
    return 'Trạm dừng chặng $stage';
  }

  @override
  String get roadmapInProgressBadge => 'Đang học';

  @override
  String get roadmapSkillVocabulary => 'Từ vựng';

  @override
  String get roadmapSkillListening => 'Nghe hiểu';

  @override
  String get roadmapSkillReading => 'Đọc hiểu';

  @override
  String get roadmapSkillGrammar => 'Ngữ pháp';

  @override
  String get roadmapSkillSpeaking => 'Luyện nói';

  @override
  String get roadmapSkillPronunciation => 'Phát âm IPA';

  @override
  String get roadmapSummitBadge => 'ĐỈNH CHINH PHỤC';

  @override
  String get roadmapSummitTitle => 'Đánh giá cuối khóa';

  @override
  String get roadmapSummitSubtitle =>
      'Đánh giá năng lực để xây dựng lộ trình tiếp theo.';

  @override
  String get roadmapSummitContinue => 'Tiếp tục bài đánh giá';

  @override
  String get roadmapSummitCompleted => 'Đã hoàn thành';

  @override
  String get roadmapSummitInProgressBadge => 'Phiên đang mở';

  @override
  String get roadmapSummitLockedHint =>
      'Hoàn thành các bài học còn lại trong lộ trình để mở khóa bài đánh giá cuối khóa.';

  @override
  String get roadmapSummitLoading => 'Đang kiểm tra điều kiện đánh giá...';

  @override
  String get practiceLearningSection => 'Học tập';

  @override
  String get practiceTrainingSection => 'Rèn luyện';

  @override
  String get practiceVocabularyDescription =>
      'Khám phá từ vựng theo từ và chủ đề.';

  @override
  String get practiceSubtitle => 'Hôm nay bạn muốn rèn luyện gì?';

  @override
  String get practiceOtherActivities => 'Công cụ học tập';

  @override
  String get practiceCommunicationSection => 'Luyện giao tiếp';

  @override
  String get practiceSkillsSection => 'Rèn luyện kỹ năng';

  @override
  String get practiceStartSpeaking => 'Bắt đầu';

  @override
  String get practiceAssignmentsSubtitle => 'Luyện tập theo chủ đề và kỹ năng';

  @override
  String get practiceDictionarySubtitle => 'Tìm nghĩa, ví dụ và cách sử dụng';

  @override
  String get practiceFlashcardsSubtitle => 'Học nhanh, nhớ lâu với thẻ từ';

  @override
  String get practiceWordLookup => 'Tra cứu từ vựng';

  @override
  String get vocabDictionary => 'Từ điển';

  @override
  String get vocabDictionarySubtitle => 'Tra cứu nghĩa, phiên âm';

  @override
  String get practiceVocabularyCardDescription => 'Ôn tập, ghi nhớ lâu.';

  @override
  String get practicePronunciationCardDescription => 'Phát âm chuẩn IPA.';

  @override
  String get practiceSpeakingCardTitle => 'Luyện nói mỗi ngày';

  @override
  String get practiceSpeakingCardDescription =>
      'Tự tin giao tiếp tiếng Anh qua những tình huống thực tế.';

  @override
  String get practiceGamesCardTitle => 'Mini Games';

  @override
  String get practiceGamesCardDescription =>
      'Vừa học vừa chơi qua thử thách từ vựng';

  @override
  String get todayPlanTitle => 'Kế hoạch hôm nay';

  @override
  String get todayPlanProgress => 'Tiến độ hôm nay';

  @override
  String get todayPlanActivities => 'Hoạt động trong ngày';

  @override
  String get todayPlanCompleted => 'Hoàn thành kế hoạch hôm nay';

  @override
  String get todayPlanCompletedBody =>
      'Bạn đã hoàn thành các hoạt động được đề xuất hôm nay.';

  @override
  String get todayPlanEmpty => 'Hiện chưa có hoạt động phù hợp';

  @override
  String get todayPlanEmptyBody =>
      'Hãy tiếp tục học theo lộ trình hoặc quay lại sau.';

  @override
  String get todayPlanContinue => 'Tiếp tục kế hoạch hôm nay';

  @override
  String get todayPlanView => 'Xem kế hoạch';

  @override
  String get todayPlanReview => 'Xem lại';

  @override
  String get todayPlanError => 'Chưa tải được kế hoạch. Vui lòng thử lại.';

  @override
  String get todayPlanRefreshError =>
      'Chưa cập nhật được kế hoạch. Kế hoạch trước đó vẫn được giữ lại.';

  @override
  String get todayPlanUnavailable =>
      'Không thể mở hoạt động này. Vui lòng thử lại sau.';

  @override
  String get todayPlanUnavailableLabel => 'Chưa hỗ trợ';

  @override
  String get todayPlanRemoved => 'Không còn khả dụng';

  @override
  String get todayPlanDone => 'Đã xong';

  @override
  String get todayPlanAssignment => 'Bài tập';

  @override
  String get todayPlanActivity => 'Hoạt động học tập';

  @override
  String get todayPlanSkillVocabulary => 'Từ vựng';

  @override
  String get todayPlanSkillGrammar => 'Ngữ pháp';

  @override
  String get todayPlanSkillPronunciation => 'Phát âm';

  @override
  String get todayPlanSkillCommunication => 'Giao tiếp';

  @override
  String get todayPlanSkillListening => 'Luyện nghe';

  @override
  String get todayPlanSkillReading => 'Luyện đọc';

  @override
  String get todayPlanSkillWriting => 'Luyện viết';

  @override
  String get todayPlanSkillUnknown => 'Luyện tập';

  @override
  String get todayPlanSkillVocabularyDescription => 'Ôn và mở rộng vốn từ.';

  @override
  String get todayPlanSkillGrammarDescription =>
      'Thực hành cấu trúc câu và ngữ pháp.';

  @override
  String get todayPlanSkillPronunciationDescription =>
      'Luyện âm và độ rõ khi phát âm.';

  @override
  String get todayPlanSkillCommunicationDescription =>
      'Thực hành giao tiếp trong tình huống thực tế.';

  @override
  String get todayPlanSkillListeningDescription => 'Luyện nghe và nắm ý chính.';

  @override
  String get todayPlanSkillReadingDescription => 'Luyện đọc và hiểu nội dung.';

  @override
  String get todayPlanSkillWritingDescription => 'Luyện viết câu rõ ràng.';

  @override
  String get todayPlanSkillUnknownDescription => 'Củng cố kỹ năng tiếng Anh.';

  @override
  String todayPlanMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String todayPlanMinutesProgress(int done, int budget) {
    return '$done / $budget phút';
  }

  @override
  String todayPlanMinutesDone(int minutes) {
    return '$minutes phút đã hoàn thành';
  }

  @override
  String todayPlanEstimate(int minutes) {
    return 'Kế hoạch khoảng $minutes phút';
  }

  @override
  String todayPlanBudget(int minutes) {
    return 'Mục tiêu $minutes phút';
  }

  @override
  String todayPlanPercent(int percent) {
    return '$percent% hoàn thành';
  }

  @override
  String todayPlanUnits(int done, int total) {
    return '$done/$total';
  }

  @override
  String get todayPlanReasonSrs => 'Có từ vựng đến hạn ôn tập';

  @override
  String get todayPlanReasonRoadmap => 'Bước tiếp theo trong lộ trình';

  @override
  String get todayPlanReasonPhoneme => 'Phát âm này cần luyện thêm';

  @override
  String get todayPlanReasonSkill => 'Kỹ năng này cần cải thiện';

  @override
  String get todayPlanReasonGoal => 'Phù hợp với mục tiêu học của bạn';

  @override
  String get todayPlanReasonOverdue => 'Bài tập đã quá hạn';

  @override
  String get todayPlanReasonDue => 'Bài tập sắp đến hạn';

  @override
  String get todayPlanReasonCourse => 'Theo lịch học của khóa học';

  @override
  String get todayPlanReasonStreak => 'Giúp duy trì chuỗi học tập';

  @override
  String get todayPlanReasonDefault => 'Gợi ý cho bạn';

  @override
  String get todayPlanOverdue => 'Quá hạn';

  @override
  String get todayPlanDue => 'Sắp đến hạn';

  @override
  String get scenarioDiscovery => 'Luyện nói tiếng Anh';

  @override
  String get scenarioSearch => 'Tìm tình huống';

  @override
  String get scenarioCreateTitle => 'Cá nhân hóa';

  @override
  String get scenarioDetail => 'Chi tiết tình huống';

  @override
  String get scenarioCreateSubtitle =>
      'Tạo nhân vật và tình huống của riêng bạn.';

  @override
  String get scenarioCreate => 'Tạo tình huống';

  @override
  String get scenarioMine => 'Tình huống của tôi';

  @override
  String get scenarioEmpty => 'Bắt đầu với tình huống đầu tiên của bạn.';

  @override
  String get scenarioEdit => 'Sửa tình huống';

  @override
  String get scenarioDelete => 'Xóa tình huống';

  @override
  String get scenarioDeleteConfirm =>
      'Xóa tình huống này? Báo cáo các hội thoại trước vẫn được giữ lại.';

  @override
  String get scenarioSave => 'Lưu tình huống';

  @override
  String get scenarioTitle => 'Tên tình huống';

  @override
  String get scenarioSituation => 'Bối cảnh hội thoại';

  @override
  String get scenarioRole => 'Nhân vật';

  @override
  String get scenarioBehavior => 'Phong cách giao tiếp của AI';

  @override
  String get scenarioGoals => 'Mục tiêu luyện tập';

  @override
  String get scenarioLevel => 'Trình độ tiếng Anh';

  @override
  String get scenarioHints => 'Câu gợi ý';

  @override
  String get scenarioAdvanced => 'Tùy chọn thêm';

  @override
  String get scenarioProfileLevel => 'Theo hồ sơ';

  @override
  String get scenarioAddGoal => 'Thêm mục tiêu';

  @override
  String get scenarioAddHint => 'Thêm câu';

  @override
  String get scenarioRemove => 'Xóa';

  @override
  String get scenarioIdea => 'Mô tả ý tưởng hội thoại';

  @override
  String get scenarioQuotaTitle => 'Hết lượt sử dụng';

  @override
  String get scenarioQuotaBody =>
      'Bạn đã đạt giới hạn của gói hiện tại. Vui lòng nâng cấp để tiếp tục luyện tập hoặc quay lại vào ngày mai.';

  @override
  String get scenarioUpgrade => 'Nâng cấp ngay';

  @override
  String get scenarioLater => 'Để sau';

  @override
  String get scenarioSystemTab => 'Hệ thống';

  @override
  String get scenarioOwnedTab => 'Của tôi';

  @override
  String get scenarioAll => 'Tất cả';

  @override
  String get scenarioOngoing => 'Đang luyện';

  @override
  String get scenarioNoOngoing => 'Chưa có hội thoại đang luyện.';

  @override
  String get scenarioProfileUnavailable =>
      'Chưa có trình độ trong hồ sơ. Bạn có thể chọn trình độ bên dưới.';

  @override
  String scenarioInputLimit(String field, int count) {
    return '$field: tối đa $count ký tự.';
  }

  @override
  String get scenarioSuggest => 'Nhờ AI gợi ý';

  @override
  String get scenarioSuggestCost =>
      'Mỗi lần gợi ý dùng 1 lượt AI, kể cả khi nội dung bị từ chối.';

  @override
  String get scenarioSuggesting => 'AI đang giúp bạn xây dựng tình huống...';

  @override
  String get scenarioPreview => 'Tình huống được gợi ý';

  @override
  String get scenarioApply => 'Áp dụng và tạo';

  @override
  String get scenarioEditMore => 'Chỉnh sửa thêm';

  @override
  String get scenarioRejected => 'Nội dung gợi ý chưa phù hợp.';

  @override
  String get scenarioMissing =>
      'Tình huống không còn tồn tại hoặc không khả dụng.';

  @override
  String get scenarioDuplicate => 'Bạn đã có tình huống cùng tên.';

  @override
  String get scenarioLimit =>
      'Bạn đã đạt giới hạn tình huống của gói hiện tại.';

  @override
  String get scenarioMalformed =>
      'AI chưa tạo được tình huống hợp lệ. Vui lòng thử lại sau.';

  @override
  String get scenarioUnavailable =>
      'AI tạm thời gián đoạn. Vui lòng thử lại sau.';

  @override
  String get scenarioDiscardTitle => 'Bỏ thay đổi?';

  @override
  String get scenarioDiscardMessage =>
      'Các thay đổi chưa lưu sẽ bị mất. Tiếp tục chỉnh sửa để lưu lại.';

  @override
  String get scenarioDiscard => 'Bỏ thay đổi';

  @override
  String get scenarioKeepEditing => 'Tiếp tục sửa';

  @override
  String get scenarioPractice => 'Bắt đầu luyện nói';

  @override
  String get scenarioUsage => 'Lượt AI';

  @override
  String get scenarioUnlimited => 'Không giới hạn';

  @override
  String scenarioUsageLeft(int count) {
    return 'Còn $count lượt AI hôm nay';
  }

  @override
  String scenarioCount(int count, int limit) {
    return '$count/$limit tình huống';
  }

  @override
  String scenarioTurnsPerSession(int count) {
    return '$count lượt nói mỗi phiên tự tạo';
  }

  @override
  String scenarioLength(int min, int max) {
    return 'Nhập từ $min đến $max ký tự.';
  }

  @override
  String speakingTurnsLeft(int count) {
    return 'Còn $count lượt nói';
  }

  @override
  String get speakingTurnLimit =>
      'Bạn đã hết lượt nói. Kết thúc hội thoại để xem báo cáo.';

  @override
  String get speakingRestoring => 'Đang khôi phục cuộc hội thoại...';

  @override
  String get speakingRestoringSubtitle =>
      'Đang kết nối lại và đồng bộ nội dung.';

  @override
  String get ipaErrorNoSpeech =>
      'Không phát hiện tiếng nói, bạn hãy nói to và rõ hơn nhé.';

  @override
  String get ipaErrorUnsupportedAudioFormat =>
      'Định dạng âm thanh không được hỗ trợ. Vui lòng ghi âm lại.';

  @override
  String get ipaErrorEmptyOrCorruptedAudio =>
      'Bản ghi quá ngắn hoặc bị lỗi. Hãy ghi âm rõ ràng tối thiểu 0,5 giây nhé.';

  @override
  String get ipaErrorQuotaExceeded =>
      'Bạn đã hết lượt chấm phát âm AI hôm nay. Nâng cấp gói để tiếp tục luyện tập.';

  @override
  String get ipaErrorServiceUnavailable =>
      'Dịch vụ chấm phát âm tạm thời gián đoạn. Vui lòng thử lại sau ít phút.';

  @override
  String get ipaErrorPhonemeNotFound => 'Không tìm thấy âm IPA này.';

  @override
  String get ipaErrorPracticeLogNotFound =>
      'Không tìm thấy bản ghi lịch sử luyện tập này.';

  @override
  String get ipaResultPlayUserAudio => 'Nghe lại giọng bạn';

  @override
  String get ipaResultPlayReferenceAudio => 'Nghe mẫu chuẩn';

  @override
  String get ipaHistoryPracticeThisWord => 'Luyện lại từ này';

  @override
  String get ipaHistoryDetailTitle => 'Chi tiết lần luyện';

  @override
  String get ipaHistoryDetailBackAndRefresh => 'Quay lại và làm mới lịch sử';

  @override
  String get ipaHistoryLoadMoreError => 'Không thể tải thêm lịch sử luyện tập.';

  @override
  String get ipaHistoryFilterAllWords => 'Tất cả từ';

  @override
  String get speakingHistoryEvaluating => 'Đang tạo báo cáo';

  @override
  String get speakingHistoryEvaluationFailed => 'Chưa thể tạo báo cáo';

  @override
  String get speakingHistoryCompleted => 'Đã có báo cáo';

  @override
  String get speakingHistoryStatusUnknown => 'Chưa rõ trạng thái';

  @override
  String get assessmentEstimatedProficiency => 'Trình độ ước lượng';

  @override
  String get assessmentSkillScore => 'Điểm kỹ năng / 100';

  @override
  String assessmentEstimatedProbability(int percent) {
    return 'Xác suất ước lượng: $percent%';
  }

  @override
  String get assessmentEstimateDisclaimer =>
      'Kết quả là ước lượng trình độ dựa trên bài kiểm tra thích ứng, không thay thế chứng chỉ CEFR chính thức.';

  @override
  String assessmentSkillNumber(int number) {
    return 'Kỹ năng $number';
  }

  @override
  String get assessmentComparisonNote =>
      'Điểm từ các phương pháp đánh giá khác nhau không thể so sánh trực tiếp.';

  @override
  String get tutorTitle => 'Gia sư NexLingo';

  @override
  String get tutorMinimize => 'Thu nhỏ trò chuyện';

  @override
  String get tutorSubtitle => 'Gia sư AI';

  @override
  String get tutorNew => 'Hội thoại mới';

  @override
  String get tutorHistory => 'Hội thoại';

  @override
  String get tutorUntitled => 'Hội thoại mới';

  @override
  String get tutorEmpty => 'Bạn muốn tìm hiểu điều gì?';

  @override
  String get tutorHello => 'Chào bạn!';

  @override
  String get tutorStarterGrammar => 'Ngữ pháp';

  @override
  String get tutorStarterCorrect => 'Sửa câu';

  @override
  String get tutorStarterVocabulary => 'Từ mới';

  @override
  String get tutorEmptyHistory => 'Các cuộc trò chuyện sẽ xuất hiện tại đây';

  @override
  String get tutorPromptGrammar =>
      'Giải thích cách dùng thì hiện tại hoàn thành.';

  @override
  String get tutorPromptCorrect => 'Giúp tôi sửa một câu tiếng Anh.';

  @override
  String get tutorPromptVocabulary => 'Giúp tôi học từ vựng theo ngữ cảnh.';

  @override
  String get tutorPromptMistakes => 'Tôi thường mắc lỗi gì?';

  @override
  String get tutorPromptToday => 'Hôm nay tôi nên học gì?';

  @override
  String get tutorPromptCompare => 'Giải thích sự khác nhau giữa say và tell.';

  @override
  String get tutorComposer => 'Hỏi gia sư ...';

  @override
  String get tutorSend => 'Gửi';

  @override
  String get tutorStop => 'Dừng trả lời';

  @override
  String get tutorRetry => 'Thử lại';

  @override
  String get tutorCheck => 'Kiểm tra lại';

  @override
  String get tutorLoadMore => 'Hội thoại trước';

  @override
  String get tutorOlder => 'Tin nhắn trước';

  @override
  String get tutorLatest => 'Tin nhắn mới nhất';

  @override
  String get tutorCopy => 'Sao chép câu trả lời';

  @override
  String get tutorCopied => 'Đã sao chép';

  @override
  String get tutorSending => 'Đang gửi';

  @override
  String get tutorThinking => 'Đang chuẩn bị câu trả lời';

  @override
  String get tutorWriting => 'Đang trả lời';

  @override
  String get tutorDisclaimer =>
      'Nội dung tạo bởi AI. Vui lòng sử dụng chỉ để tham khảo.';

  @override
  String get tutorCancelled => 'Đã dừng trả lời';

  @override
  String get tutorFailed => 'Phản hồi bị gián đoạn';

  @override
  String get tutorWaiting =>
      'Hệ thống vẫn đang xử lý. Bạn có thể quay lại sau hoặc kiểm tra lại.';

  @override
  String get tutorUncertain => 'Chưa xác nhận gửi thành công';

  @override
  String get tutorDelete => 'Xóa hội thoại';

  @override
  String get tutorDeleteBody =>
      'Thao tác này sẽ xóa hội thoại và các tệp đính kèm.';

  @override
  String get tutorCancel => 'Hủy';

  @override
  String get tutorSources => 'Nguồn tham khảo';

  @override
  String get tutorSourceUnavailable =>
      'Nguồn này chưa hỗ trợ mở trực tiếp trong ứng dụng.';

  @override
  String get tutorAttachment => 'Đính kèm tài liệu';

  @override
  String get tutorDocuments => 'Tài liệu';

  @override
  String get tutorSummary => 'Tóm tắt';

  @override
  String get tutorProcessing => 'Đang xử lý tài liệu';

  @override
  String get tutorReady => 'Sẵn sàng';

  @override
  String get tutorNoText => 'Không đọc được nội dung chữ';

  @override
  String get tutorDocumentFailed => 'Tài liệu không khả dụng';

  @override
  String get tutorTruncated =>
      'AI chỉ đọc được một phần tài liệu trong giới hạn xử lý.';

  @override
  String get tutorExpires => 'Hết hạn';

  @override
  String get tutorPage => 'Trang';

  @override
  String get tutorUploadWaiting =>
      'Chưa xác nhận trạng thái tải lên. Kiểm tra tài liệu trước khi tải lại.';

  @override
  String get tutorAskMaterial => 'Hỏi AI về tài liệu này';

  @override
  String get tutorUnknown => 'Chưa có trạng thái';

  @override
  String get tutorErrorGeneric => 'Không thể kết nối. Vui lòng thử lại.';

  @override
  String get tutorError9500 =>
      'Hội thoại không tồn tại hoặc bạn không có quyền truy cập.';

  @override
  String get tutorError9501 => 'Câu hỏi vượt quá giới hạn ký tự hiện tại.';

  @override
  String get tutorError9502 => 'Câu trả lời trước đang được xử lý.';

  @override
  String get tutorError9503 =>
      'Gia sư AI đang bận. Vui lòng thử lại sau ít phút.';

  @override
  String get tutorError9504 => 'Phản hồi bị gián đoạn. Bạn có thể thử lại.';

  @override
  String get tutorError9505 =>
      'Tài liệu không tồn tại hoặc bạn không có quyền truy cập.';

  @override
  String get tutorError9506 => 'Tài liệu vẫn đang được xử lý.';

  @override
  String get tutorError9507 => 'Không đọc được nội dung chữ trong tài liệu.';

  @override
  String get tutorError9508 => 'Định dạng tệp này chưa được hỗ trợ.';

  @override
  String get tutorError9509 =>
      'Tệp trống hoặc vượt quá dung lượng cho phép hiện tại.';

  @override
  String get tutorError9510 => 'Hội thoại đã đạt giới hạn tệp đính kèm.';

  @override
  String get tutorError9511 => 'Tin nhắn này không còn khả dụng.';

  @override
  String get tutorError9512 => 'Gia sư AI tạm thời không khả dụng.';

  @override
  String get tutorError9513 => 'Bạn đã đạt giới hạn câu hỏi hôm nay.';

  @override
  String get tutorError9514 =>
      'Bạn gửi quá nhanh. Hãy đợi một chút trước khi thử lại.';

  @override
  String get tutorError9515 => 'Không tìm thấy kết quả bài làm này.';

  @override
  String get tutorAskQuestion => 'Hỏi AI về câu này';

  @override
  String get tutorQuestionPrompt =>
      'Giải thích câu này và câu trả lời của mình nhé.';

  @override
  String get tutorQuestionContext => 'Câu hỏi trong bài làm';

  @override
  String get tutorWithoutContext => 'Tiếp tục không kèm ngữ cảnh';

  @override
  String get tutorRemoved =>
      'Tài liệu đã bị xóa. Bạn vẫn có thể xem lại cuộc trò chuyện.';

  @override
  String get tutorConfigRetry => 'Kiểm tra khả dụng';

  @override
  String get tutorUnlimited => 'Không giới hạn câu hỏi gia sư';

  @override
  String tutorRemaining(int count) {
    return 'Còn $count câu hỏi hôm nay';
  }

  @override
  String tutorResetAt(String time) {
    return 'Lượt mới lúc $time';
  }

  @override
  String tutorRetryAt(String time) {
    return 'Có thể gửi lại lúc $time';
  }

  @override
  String tutorUpgradeTo(String plan) {
    return 'Nâng cấp lên $plan';
  }

  @override
  String get tutorLimitTitle => 'Đã đạt giới hạn sử dụng';

  @override
  String get tutorLimitBody => 'Bạn đã dùng hết lượt của tính năng này.';

  @override
  String get tutorSlide => 'Slide';

  @override
  String get tutorSheet => 'Sheet';

  @override
  String get tutorSection => 'Đoạn';

  @override
  String get tutorLocation => 'Vị trí';

  @override
  String vocabPartOfSpeech(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'NOUN': 'Danh từ',
      'VERB': 'Động từ',
      'MODAL_VERB': 'Động từ khuyết thiếu',
      'PHRASAL_VERB': 'Cụm động từ',
      'ADJECTIVE': 'Tính từ',
      'ADVERB': 'Trạng từ',
      'PRONOUN': 'Đại từ',
      'PREPOSITION': 'Giới từ',
      'CONJUNCTION': 'Liên từ',
      'DETERMINER': 'Từ hạn định',
      'INTERJECTION': 'Thán từ',
      'NUMERAL': 'Số từ',
      'PHRASE': 'Cụm từ',
      'other': '',
    });
    return '$_temp0';
  }
}
