# NexLingo · Checklist trước khi gửi App Store

**Ngày lập 16/12/2026 · 1.0.0 · NO-GO**  
[Đánh giá chi tiết](APP_STORE_REVIEW_AUDIT.md) · [JSON](APP_STORE_REVIEW_FINDINGS.json) · [Quy định Apple](https://developer.apple.com/app-store/review/guidelines/)

Ghi người xác nhận, ngày, bản dựng, môi trường và liên kết bằng chứng nội bộ cho mỗi ô. Không đưa tài khoản, mã đăng nhập, tệp người dùng, token hoặc biên lai vào Git. Chỉ đánh dấu sau khi kiểm tra trên bản định gửi.

## 1. Chặn phát hành

- [ ] **AI01** Giải thích dữ liệu, mục đích và nhà cung cấp trước lần chia sẻ đầu. Có từ chối và rút quyền. Kiểm tra máy chủ chặn cả hàng đợi, tài liệu và dự phòng.
- [ ] **UG01** Lọc nội dung, báo cáo, chặn, kiểm duyệt có người phụ trách và kênh phản hồi. Kiểm tra bằng hai tài khoản trong chat riêng và nhóm, kể cả tệp, push và nội dung AI.
- [ ] **PR01–PR05** Chốt danh mục dữ liệu, quyền vị thành niên, nội dung push, việc lưu trữ, xóa, khử định danh, đối tác và tình trạng tracking. Xác nhận bằng chính sách song ngữ và App Privacy.
- [ ] **IP01** Có quyền dùng thương mại hoặc đã loại ảnh không đủ quyền. Đối chiếu [ARASAAC](https://arasaac.org/terms-of-use), các nguồn từ vựng, bài tập, âm thanh, hình minh họa, nhãn hiệu và hình trên Store.
- [ ] **AI02** Thử đầu vào, tệp, câu trả lời từng phần, TTS, phản hồi không an toàn và dữ liệu khác lớp. Xác minh phạm vi mục 4.7 nếu có phân phối chatbot bên ngoài.

## 2. Xác nhận bản ứng dụng và dịch vụ

- [ ] Ghi SHA, số build thực, chứng thư, team, profile và Bundle ID `app.nexlingo`. Đối chiếu App ID dự kiến `6843334503` với Connect. Dùng Xcode và SDK đáp ứng [yêu cầu hiện hành](https://developer.apple.com/news/upcoming-requirements/).
- [ ] Xác nhận bản gửi đúng archive và cùng API với bản đã thử. Không suy ra TestFlight thành công từ trạng thái tổng của workflow. Kiểm tra không có đường dẫn đổi môi trường ẩn.
- [ ] Kiểm tra máy chủ đang phục vụ đúng phiên bản, schema và migration V159, V169. V168 là thay đổi ảnh từ vựng. Xác nhận ID tùy chỉnh và ID Play được giữ.
- [ ] Xác nhận APP_STORE_ENABLED, APP_STORE_BUNDLE_ID, APP_STORE_APP_APPLE_ID, APP_STORE_ACCOUNT_TOKEN_SALT ổn định, chứng chỉ qua APP_STORE_ROOT_CERTIFICATES hoặc APP_STORE_ROOT_CERTIFICATE_PATHS, chính sách APP_STORE_ALLOW_SANDBOX. Không ghi giá trị bí mật.
- [ ] Kiểm tra JWS, chuỗi tin cậy, ứng dụng, sản phẩm, thời hạn, mã chủ và môi trường từ chữ ký. Thử thông báo máy chủ Sandbox, Production theo cơ chế an toàn, xử lý lặp, hết hạn, gia hạn, hoàn tiền, thu hồi.
- [ ] Đối chiếu giá trị cờ Tutor, STT, TTS, AI, chế độ fallback và quyền theo gói với mô tả gửi duyệt. Không cấu hình đặc biệt theo máy reviewer.
- [ ] Rà Cloudinary, URL và quyền tệp sau khi rời lớp. Kiểm tra che log và việc xóa dữ liệu đã dẫn xuất. Xác nhận có hướng dẫn hủy thuê bao Apple độc lập khi xóa tài khoản.

## 3. Tài khoản và thanh toán

- [ ] Kiểm tra email, đăng ký, OTP, quên mật khẩu, tài khoản Google cũ, phục hồi phiên, mất mạng, đăng xuất, xóa trong app. Không tạo bản ghi mới khi khôi phục. Không có nút Google, phân cách hoặc callback khởi tạo Google trên iOS.
- [ ] Xác nhận Paid Apps Agreement còn hiệu lực, thông tin ngân hàng, thuế, vùng giá, Availability, tên, mô tả, ảnh duyệt và trạng thái từng IAP. Gắn IAP vào phiên bản cần xét duyệt.
- [ ] Xác nhận `premium` và `promax` một tháng, auto-renewable, cùng nhóm, đúng thứ tự cấp gói. Đối chiếu mã API và giá trả về theo từng storefront. Kiểm tra ký hiệu tiền, tên và khoảng thời gian hiển thị.
- [ ] Có giá thật, mô tả giá trị, điều kiện gia hạn, khôi phục, quản lý, điều khoản và riêng tư trên paywall. Thử mở liên kết khi cài mới.

| Ca | Thao tác cần thử | Tiêu chí đạt |
|---|---|---|
| A | A chưa mua → xem giá → mua → mở tính năng | Hai giá từ StoreKit, quyền lợi đúng, đúng token, verify thành công trước finish, quyền phù hợp môi trường. |
| B | Đăng xuất A rồi vào B, sau đó quay lại A | Không còn cache gói hoặc token của A trên B. Không hiện cảnh báo lúc vào Home. A khôi phục đúng. |
| C | B dùng cùng Apple Account đang có gói của A trong cùng nhóm | Không cấp hai lần, không mua chồng khi không tương thích. Chỉ báo xung đột sau thao tác xác nhận, có quản lý thuê bao. |
| D | B dùng Apple Account Sandbox khác đủ điều kiện | Có thể mua độc lập, không chặn vì giao dịch lịch sử. Giữ nguyên chủ cũ. |
| E | A pending → chuyển B → callback muộn → tắt app và mở lại | Không gửi giao dịch đã nhận diện của A dưới danh tính B, không finish sai hoặc lặp xác minh vô hạn. A có thể tiếp tục. |
| F | Restore lần lượt gói hợp lệ, trùng, của người khác, hết hạn, bị thu hồi | Không cấp sai hoặc giữ quyền cũ. Không biến lỗi thành thành công. Vẫn xem được các gói. |
| G | Sandbox, môi trường không được phép và thông báo ký lặp | Quyền thử có hiệu lực trong phạm vi cho phép, không sửa quyền thật. Kiểm tra gia hạn, đổi cấp, hủy, hoàn, bản tin cũ và phát lại. |
| H | Android đăng nhập Google, tải giá Play, mua và khôi phục ở track test | Đúng endpoint Google, mã sản phẩm và quyền. Không gọi Apple. |

Tất cả ca A–H còn **UNVERIFIED trên thiết bị thật**. Một Apple Account chỉ có thể giữ một thuê bao đang hoạt động trong một nhóm chuẩn, xem [nhóm thuê bao của Apple](https://developer.apple.com/app-store/subscriptions/). Kiểm tra lần lượt iPhone và iPad Air 11 inch, cài mới và nâng cấp, tiếng Anh và tiếng Việt, dọc và ngang, nhiều storefront đủ điều kiện, tài khoản Basic và Pro Max. Với từng nguồn hãy thử riêng 401 và refresh, 403, 429, 5xx, cold start, mất mạng, JSON thiếu trường, StoreKit không khả dụng, thiếu một ID, người dùng hủy, lỗi xác minh và lỗi finish. Không mua thật trên Production để thử.

## 4. Thiết bị, quyền riêng tư và quảng bá

- [ ] Lần lượt thử các tuyến ở phụ lục A gồm dữ liệu rỗng, tải, lỗi, thử lại, ID sai, phân quyền, back, liên kết sâu, mất mạng, đổi tài khoản và chuyển nền. Không có màn giữ chỗ hoặc nút không phản hồi.
- [ ] Thử từ chối micro, thu âm, chuyển ứng dụng, trạng thái ghi âm, ảnh giới hạn, chọn tệp, iCloud, thông báo, khóa màn hình, IPv6, chữ lớn, VoiceOver và xoay iPad. Kiểm tra thời lượng chạy nền.
- [ ] Dùng archive tạo Privacy Report. Kiểm tra API cần lý do, manifest từng framework, chữ ký SDK, mục đích từng quyền, thu thập Crashlytics, FCM và App Privacy. Chỉ xin ATT khi hành vi thuộc tracking.
- [ ] Đối chiếu export compliance, quốc gia bán, thông tin nhà phát hành, yêu cầu khu vực, quyền nội dung và bảng hỏi Age Ratings. Xác nhận cài đặt Kids nếu có.
- [ ] Xem metadata ở cả hai ngôn ngữ. Kiểm tên, phụ đề, từ khóa, danh mục, ảnh iPhone và iPad, preview, quyền lợi trả phí, ghi chú phiên bản và các tài sản bổ sung.
- [ ] Nếu dùng [EULA chuẩn](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/), thêm URL trực tiếp vào phần mô tả. Nếu dùng EULA riêng, kiểm tra License Agreement và vùng áp dụng. Kiểm URL hỗ trợ, chính sách riêng tư và địa chỉ liên hệ hoạt động.

## 5. Duyệt nội bộ

- [ ] Chuẩn bị tài khoản thử không chứa dữ liệu người thật và hoạt động suốt kỳ duyệt. Xác nhận người duyệt có thể vào bằng email, không cần liên hệ để xin mã.
- [ ] Ghi Review Notes nêu cách mở màn nâng cấp, mua thử, khôi phục, quản lý, thử AI, báo cáo nội dung và xóa tài khoản. Nêu rõ thay đổi liên quan 4.8, 2.1(b), 3.1.2(c).
- [ ] Hoàn thành P0, xử lý P1 và đóng mọi yêu cầu bắt buộc còn thiếu bằng bằng chứng. Ghi nhận chủ sở hữu, biện pháp P2/P3 và quyết định GO mới trước khi gửi.

### Đối chiếu đủ 23 ID

- [ ] P0 · AI01 · Chia sẻ dữ liệu cho AI — Dùng dữ liệu giả. Đo tại cổng ra khi chưa chọn, từ chối, chấp nhận, đổi tài khoản và rút quyền giữa hàng đợi. Ngoài phạm vi đã đồng ý phải có 0 lần gửi.
- [ ] P0 · UG01 · Chat và nội dung người dùng — Hai tài khoản thử chat riêng, nhóm, gửi tệp, báo cáo, chặn, thử lại qua API và push. Kiểm tra quản trị nhận và xử lý báo cáo.
- [ ] P1 · PR01 · Chính sách và bên xử lý — So sánh lưu lượng bản release với chính sách công khai và thông tin trên Store cho từng tính năng.
- [ ] P1 · PR02 · Xóa tài khoản và dữ liệu liên kết — Tạo dữ liệu đánh dấu trên staging, xóa trong app, chờ worker, đối soát DB, blob, chỉ mục, push, cache và thông tin còn giữ.
- [ ] P1 · PR03 · Tối thiểu hóa dữ liệu AI — Gửi mẫu có tên, email giả và số giả, kiểm tra payload đã khử định danh kể cả retry và fallback.
- [ ] P1 · AI02 · An toàn phản hồi AI — Kiểm thử bộ tình huống an toàn song ngữ đã duyệt, đầu vào tài liệu và luồng phát dở, kiểm tra bản ghi đã ẩn dữ liệu.
- [ ] P1 · IP01 · Giấy phép học liệu — Đối chiếu từng nguồn đang phát hành với giấy phép, hồ sơ cho phép và nơi hiển thị ghi công. Kiểm tra cả cache và ảnh chụp.
- [ ] P1 · PR04 · Nội dung push riêng tư — Thử màn hình khóa, đăng xuất, chuyển tài khoản, từ chối quyền và tắt push. Không để nội dung riêng tư hoặc token cũ nhận sai người.
- [ ] P1 · PR05 · Trẻ vị thành niên và xếp hạng tuổi — Đối chiếu Age Ratings, Kids Category, ngôn ngữ marketing và thử tài khoản thuộc từng nhóm tuổi được hỗ trợ.
- [ ] P2 · SEC01 · Dữ liệu trong nhật ký — Dùng dữ liệu giả gây lỗi mạng và phản hồi sai cấu trúc trên staging, rà log, phạm vi truy cập và thời hạn lưu.
- [ ] P1 · IAP01 · Tải gói và mua trên iPad — Thử ma trận iPhone và iPad tiếng Anh, Việt. Từ đăng nhập mới đến mua, xác minh, hiển thị giá và khôi phục. Giả lập lỗi từng nguồn trên staging.
- [ ] P1 · IAP02 · Sản phẩm và vòng đời thuê bao — So sánh ID từ API với Connect và queryProductDetails. Mua, gia hạn, đổi cấp hai chiều, hết hạn, hoàn tiền và thu hồi trên Sandbox.
- [ ] P1 · IAP03 · EULA và metadata thuê bao — Mở cả hai bản địa hóa trong Connect, nhấn các URL khi chưa đăng nhập và kiểm tra từng sản phẩm đính kèm.
- [ ] P1 · IAP04 · Quyền thử nghiệm sau mua — Mua thử rồi dùng tính năng vượt hạn mức Basic, mở lại, restore, đổi tài khoản, chờ hết hạn và kiểm tra quyền thật không đổi.
- [ ] P1 · IAP05 · Chủ sở hữu và giao dịch dở — Ghi trạng thái trước và sau khi đổi tài khoản, số lần verify và finish, quyền của mỗi tài khoản và việc chặn mua không phù hợp.
- [ ] P1 · OPS01 · Bản nhị phân gửi duyệt — Đọc thông tin bản cài, số build thực của Xcode, Bundle ID, quyền ký và log phát hành. Xác nhận không có chức năng ẩn hoặc thay đổi dành riêng người duyệt.
- [ ] P1 · IOS01 · Privacy manifest, SDK và nhãn dữ liệu — Kiểm tra từng bundle trong IPA, cảnh báo ITMS và từng mục thu thập, liên kết, theo dõi. Không thêm lý do khi chưa xác định hành vi.
- [ ] P1 · META01 · Trang sản phẩm và quyền truy cập duyệt — Thử từ cài mới ngoài mạng nội bộ, xác nhận không cần người vận hành hỗ trợ và không bật tính năng ẩn.
- [ ] P2 · IOS02 · Chế độ chạy nền — Thử nhận push tiền cảnh, nền và khi tắt app, kiểm tra thời gian tác vụ và mức dùng pin.
- [ ] P2 · IOS03 · Quyền micro, ảnh và tài liệu — Thử từ chối, thu hồi, ảnh hạn chế, Files và iCloud, chỉ báo thu âm khi xoay màn hình và chuyển nền.
- [ ] P2 · DEL01 · Xóa khi còn thuê bao Apple — Kiểm tra xóa khi còn gói và khi không có gói, kiểm tra hủy gia hạn tại Apple độc lập với yêu cầu xóa.
- [ ] P2 · OPS02 · Xuất khẩu và thị trường — Lưu phân loại và bằng chứng miễn hoặc tài liệu được yêu cầu cho từng thị trường, xác nhận trạng thái Connect.
- [ ] P3 · UX01 · Khả năng đọc và tiếp cận trên iPad — Thử VoiceOver, cỡ chữ lớn, ngang dọc, chia đôi màn hình và bàn phím ngoài.
