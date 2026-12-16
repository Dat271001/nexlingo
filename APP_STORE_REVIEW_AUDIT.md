# NexLingo · Kiểm toán trước khi gửi App Store

**NO-GO · 16/12/2026 · 1.0.0**  
Đối chiếu [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) cập nhật **16/10/2026**. Phạm vi gồm ứng dụng Flutter, API Spring Boot, Web React và bằng chứng vận hành có thể đọc. Đây là đánh giá kỹ thuật tại thời điểm kiểm tra. Chỉ Apple có quyền quyết định duyệt.

## 1. Kết luận điều hành

**Chặn gửi lại vì hai thiếu sót đã xác nhận trong mã.** Luồng AI có thể gửi âm thanh, văn bản và thông tin học viên ra bên ngoài trước khi có sự cho phép rõ ràng (AI01). Chat cho phép chia sẻ tin và tệp nhưng thiếu cơ chế lọc, báo cáo và chặn người lạm dụng (UG01). Ưu tiên xử lý cả ở API và giao diện. Không dùng cờ chỉ dành cho người duyệt.

| Phân loại | Số lượng | Phân bố |
| --- | --- | --- |
| Phát hiện | 23 | P0 2 · P1 15 · P2 5 · P3 1 |
| Trạng thái phát hiện | 23 | FAIL 2 · RISK 11 · UNVERIFIED 10 |
| Điều khoản | 219 | RISK 24 · FAIL 5 · UNVERIFIED 93 · NOT APPLICABLE 93 · PASS 4 |

Đếm phát hiện theo ID duy nhất. Đếm điều khoản theo nhãn số và tiểu mục chữ/số La Mã mà Apple in đậm, gồm cả mục cha và các số Apple chủ động để trống. Mục cha có thể phản ánh cùng một lỗi ở mục con. Không nhân số lỗi theo số điều khoản. Các yêu cầu không đánh số được xét dưới mục gần nhất. PASS chỉ bao phủ điều đã được kiểm tra trực tiếp. RISK thể hiện bằng chứng rủi ro, UNVERIFIED thể hiện thiếu dữ liệu và NOT APPLICABLE chỉ áp dụng cho phạm vi tính năng hiện tại.

### Mốc mã nguồn

| Mã | Kho | Nhánh đọc | Commit |
| --- | --- | --- | --- |
| M | Mobile | `audit/app-store-review` | `490abf574d892f882eedb4b4dbecdb83366d0ea8` |
| B | Backend | `dat_dev_v2` | `44a40fd04b3e3c34d94f20946b27f42e46704737` |
| W | Web | `main` | `e855e631a5491cea08bdec88e38db478b995c773` |

- Git Mobile ban đầu sạch. Nhánh kiểm toán có cùng commit với `main-dev` và `origin/main-dev` khi tạo. Không sửa nguồn, cấu hình, cơ sở dữ liệu hay tài khoản Store. Backend và Web giữ nguyên nhánh. Web cục bộ chậm hơn `origin/main` một commit, phần khác biệt gồm trang nguồn nội dung. Bằng chứng Web chỉ áp dụng cho SHA nêu trên.
- Kiểm kê Mobile gồm khởi động, chuyển phiên, đăng ký và OTP, khảo sát, xếp lớp, Home, lộ trình, kế hoạch ngày, từ vựng và trò chơi, ngữ pháp, đọc, nghe, IPA, luyện nói, báo cáo, đánh giá cuối, Tutor, khóa học, nộp bài, lớp trực tuyến, chat, tiến độ, xếp hạng, hồ sơ, thông báo, cài đặt và gói. Các tuyến cùng điều kiện thực thi được tách ở phụ lục.
- Backend gồm xác thực, phân quyền, lưu trữ, chat, hàng đợi nói, RAG, đánh giá, xử lý xóa, billing, thông báo và migration. Web tập trung chat giáo viên, khóa người dùng, nguồn nội dung. Phạm vi không gồm kiểm thử xâm nhập, truy cập dữ liệu người thật hoặc gọi AI trả phí.

## 2. Ba nguyên nhân bị từ chối trước đây

| Điều khoản | Kết luận | Bằng chứng và giới hạn |
|---|---|---|
| 4.8 | PASS ở mã iOS, bản nộp UNVERIFIED | S01. Đăng ký bằng email, không khởi tạo Google trên iOS. Giao diện chung và OAuth ở Android được giữ. Kiểm thử cả deep link, đăng xuất, phiên phục hồi và OTP cho tài khoản Google cũ. Không có bằng chứng OAuth trong bản Apple đang cầm đã bị tắt. |
| 2.1(b) | UNVERIFIED | IAP01, IAP04. Người dùng báo iPad Air 11 inch M3, iPadOS 27.2.1, tiếng Anh, khoảng 22 giờ 53 ngày 15/12/2026. Múi giờ chưa xác định. iPhone cùng tài khoản hiện Basic, hai giá và quyền lợi theo mô tả của người phát triển. Đó là phép thử đọc tại thời điểm khác. |
| 3.1.2(c) | UNVERIFIED | IAP03. Trong app có liên kết và trang điều khoản công khai có [EULA chuẩn](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/). Chưa xem được mô tả, trường license hay ảnh IAP trên Connect. |

### Chuỗi lỗi tải gói

1. Khi mở hoặc quay lại màn trả phí, PremiumPage gọi BillingCubit. `billingRefreshFailed` ánh xạ từ `BillingProblem.refresh`. Lỗi đọc `GET /api/v1/me/ai-usage` có thể do mạng, 401, lỗi dịch vụ hoặc giải mã trường `data.plan`. Chuỗi này không xác định mã HTTP. MySpeakingScenarioController.java:26,77 gọi PlanUsageService.java:30–42, nơi tổng hợp thêm hạn mức và số lần dùng. PlanAccessService.java:30–36 đọc gói đang hoạt động, chưa hết hạn và có nhánh BASIC. Không lấy Basic thay cho lần đọc thất bại.
2. Phiên bản trước có thứ tự chờ đọc gói rồi mới tải danh mục. Mã hiện tại trong billing_cubit.dart:506–509 chạy song song. Danh mục trả quyền lợi và mã tài khoản, sau đó StoreKit tra giá. Nếu chính danh mục lỗi, chưa có ID tin cậy để truy vấn mới. GET có thử lại hữu hạn khi lỗi tạm thời, 401 có xử lý theo phiên. Không tự mua lại. Khi chưa chắc quyền hoặc thiếu giá, khóa hành động mua tương ứng và cho tải lại.
3. Chưa có log reviewer, bằng chứng cold start, bản ghi storefront, phản hồi truy vấn hoặc bản build bị từ chối. Không quy lỗi cho iPad, Apple, cache, mật khẩu hoặc server chỉ từ ảnh. Đối chiếu log `[Billing][Apple]` với request ID, thời gian có UTC offset, tên endpoint, HTTP, thời lượng, platform, build, bundle, ID sản phẩm, notFoundIDs và chuyển trạng thái. Tuyệt đối không xuất mã giao dịch, JWS, token, nội dung hội thoại hay tài khoản.

### CI, API và điều kiện phát hành

- [Mobile run 49605028587](https://github.com/Dat271001/nexlingo/actions/runs/49605028587) trên staging `cc8f782` có cùng Git tree `340c8076b0c755d09a59482976ca44cc90265ccb`. Kiểm tra chính và Google Play Internal thành công. **Publish TestFlight bị bỏ qua**. `.github/workflows/ci.yml:306–317,342–362` yêu cầu cờ TestFlight và dùng `lib/main_production.dart`, môi trường production và lockfile. `tool/ci/testflight.sh:14–25` dùng Runner Release và Xcode quản lý build. `pubspec.yaml:19` là 1.0.0+1, không dùng số +1 để suy ra build còn trên Store. Kiểm tra [yêu cầu SDK](https://developer.apple.com/news/upcoming-requirements/) với Xcode 26 trở lên và SDK iOS/iPadOS 26 trở lên. Deployment target 15.5 là thông tin riêng.
- [Backend run 49600491238](https://github.com/ManhND17/english-app-backend/actions/runs/49600491238) trên main `f0f028f` có cùng Git tree `edab0b560a8f3bfe95b2c6842447d96e7e38ae57`. Job test và deploy Azure thành công. Điều này chưa chứng minh phiên bản phục vụ lúc duyệt, migration thực, cờ, chứng chỉ hay slot hiện tại. Không triển khai lại trong đợt audit.
- Đã GET ẩn danh trên máy chủ được cấu hình. `/api/v1/me/ai-usage` và `/api/v1/iap/apple/products` đều trả **401**. Đây là phản hồi khi không có danh tính. Chưa kiểm tra payload xác thực, POST verify, POST notifications hay dữ liệu DB thật. Không tái phát giao dịch. Bốn trang [điều khoản](https://english-app-backend-fvhdetejdng4aceg.japaneast-01.azurewebsites.net/legal/terms-of-service.html), [riêng tư](https://english-app-backend-fvhdetejdng4aceg.japaneast-01.azurewebsites.net/legal/privacy-policy.html), [hỗ trợ](https://english-app-backend-fvhdetejdng4aceg.japaneast-01.azurewebsites.net/legal/support.html) và [xóa](https://english-app-backend-fvhdetejdng4aceg.japaneast-01.azurewebsites.net/legal/account-deletion.html) trả **200**, nội dung HTML khớp nguồn Backend khi chuẩn hóa xuống dòng và khoảng trắng biên. Chưa thử gửi email hay biểu mẫu.
- Ba cấu hình dev, staging và production có thể bị ghi đè lúc build. S04 và S09 nêu cách chọn. Chưa xác minh host thực trên hai bản cài, biến bí mật, phiên bản Flutter, phiên bản phụ thuộc hoặc cờ của bản reviewer. Mã khóa `in_app_purchase 3.3.1` và `in_app_purchase_storekit 0.4.13+3` dùng StoreKit 2 mặc định theo mã plugin trong cache. Tệp workflow và tag Git không thay thế xác nhận trên thiết bị.
- Log cục bộ có sẵn `.dart_tool/review-tests.log` ghi 542 test chọn lọc qua, `.dart_tool/review-analyze.log` ghi không có issue, Backend `target/review-fix.log` ghi 117 test, không lỗi hoặc bỏ qua. Log không tự gắn SHA. Đây là bằng chứng lịch sử, không có lần chạy lại full suite, build hay mua thật trong đợt audit.

## 3. Bằng chứng đối chiếu

M, B, W lần lượt là Mobile, Backend và Web tại SHA ở trên. Mỗi dẫn chiếu ghi tên tệp và dòng theo checkout. Bảng tra cuối báo cáo và JSON chứa đường dẫn đầy đủ.

| Mã | Quan sát tĩnh | Bằng chứng |
| --- | --- | --- |
| S01 | iOS ẩn Google và phân cách, chặn BLoC, mở web và callback. Android giữ Google. Email, xác nhận OTP và phục hồi theo ID. Không phát hiện nhà cung cấp đăng nhập chính khác trong các màn đã rà. Thử tài khoản Google cũ đặt mật khẩu qua email và kiểm ID không đổi. | `M/login_page.dart:272` · `M/login_bloc.dart:46` · `M/system_oauth_browser.dart:57` · `M/system_oauth_browser.dart:86` · `M/api_authentication_remote_data_source.dart:60` · `M/api_authentication_remote_data_source.dart:91` · `M/api_authentication_remote_data_source.dart:113` · `B/PasswordResetService.java:67` · `B/PasswordResetService.java:80` · `B/PasswordResetService.java:92` · `B/CustomOAuth2UserService.java:39` · `B/CustomOAuth2UserService.java:70` |
| S02 | DI tách Apple và Google. GET danh mục trả token theo tài khoản. StoreKit gửi applicationUserName. POST verify gửi JWS. Có xử lý 401 theo phiên, mã 7005, đối chiếu môi trường ký và xử lý thông báo theo định danh. Chưa thử cấu hình cửa hàng, mạng hay giao dịch thật. | `M/bootstrap.dart:170` · `M/bootstrap.dart:199` · `M/apple_billing_store.dart:163` · `M/billing_repository_impl.dart:27` · `M/billing_repository_impl.dart:30` · `M/billing_repository_impl.dart:111` · `M/billing_repository_impl.dart:132` · `B/AppStoreBillingService.java:55` · `B/AppStoreBillingService.java:71` · `B/AppStoreBillingService.java:102` · `B/AppStoreBillingService.java:120` · `B/AppStoreBillingService.java:202` · `B/AppStoreBillingService.java:232` |
| S03 | Có lưu trữ token bảo mật, chính sách yêu cầu xác thực mặc định, nút hỗ trợ, riêng tư và xóa. Chưa chứng minh phân quyền đối tượng toàn hệ thống. | `M/secure_storage_service.dart:8` · `M/storage_module.dart:7` · `B/SecurityConfig.java:120` · `M/settings_account_content.dart:164` · `M/settings_account_content.dart:174` · `M/api_authentication_remote_data_source.dart:22` · `B/AccountIdentityAnonymizer.java:23` · `B/AccountDeletionService.java:85` |
| S04 | Runner hỗ trợ hai họ thiết bị và xoay, iOS 15.5, APNs production trong tệp, plist khai báo mã hóa, load plugin, cấu hình URL từ môi trường. Cần kiểm tra chữ ký thực tế. | `M/Info.plist:36` · `M/Info.plist:86` · `M/Runner.entitlements:5` · `M/project.pbxproj:521` · `M/project.pbxproj:525` · `M/Podfile:1` · `M/Podfile:37` · `M/pubspec.yaml:19` · `M/AppDelegate.swift:14` · `M/build_config.dart:15` |
| S05 | Mã có luồng học, thu âm, chấm, lớp và tiến độ. Không dựa riêng vào giao diện web. Bằng chứng chỉ hỗ trợ đánh giá chức năng tối thiểu. | `M/app_router.dart:416` · `M/app_router.dart:514` · `M/app_router.dart:627` · `M/app_router.dart:650` · `M/pronunciation_learning_api.dart:45` · `M/speaking_repository_impl.dart:372` · `M/tutor_routes.dart:55` · `M/classroom_routes.dart:52` |
| S06 | Đối chiếu quét toàn lib và các tuyến. Không tìm thấy điều kiện bắt đánh giá. Văn bản giữ chỗ có trong LearningPage nhưng không thấy chỗ gọi khởi tạo ngoài định nghĩa. TODO là trạng thái nghiệp vụ. | `M/pubspec.yaml:19` · `M/app_router.dart:509` · `M/learning_page.dart:16` · `M/app_localizations_en.dart:4261` · `M/email_otp_dtos.dart:41` · `M/adaptive_mapper.dart:259` · `M/minigame_repository_impl.dart:205` · `M/read_assignment_page.dart:12` |
| S07 | Bản dịch hai ngôn ngữ, im lặng khi phát lại xung đột, kiểm tra trước checkout và test giả lập lỗi gói trên bố cục điện thoại, tablet. Chưa thử tài khoản Apple thật. | `M/app_en.arb:770` · `M/app_vi.arb:770` · `M/billing_cubit.dart:365` · `M/billing_cubit.dart:408` · `M/billing_cubit.dart:661` · `M/premium_page_test.dart:106` · `M/premium_page_test.dart:140` |
| S08 | Lớp có liên kết ngoài, bộ lọc cho phép http và https. Chat ràng buộc tiền tố URL và kích thước. Kiểm quyền đọc tệp theo thành viên, URL khi rời lớp, nguồn liên kết và kiểu tệp thực. | `M/classroom_pages.dart:1029` · `B/ChatService.java:353` · `B/ChatService.java:385` · `B/ChatAttachmentService.java:45` · `B/ChatAttachmentService.java:73` · `W/ChatPage.tsx:7` |
| S09 | Cờ Apple, Tutor, lựa chọn nhà cung cấp và biến release là điều kiện chạy. Không suy diễn giá trị production từ mặc định hoặc tệp môi trường cục bộ. | `B/application.yaml:297` · `B/application.yaml:332` · `B/application.yaml:334` · `B/application.yaml:421` · `B/application.yaml:424` · `B/application.yaml:425` · `M/ci.yml:342` · `M/ci.yml:353` |

## 4. Dòng dữ liệu và đồng ý

| Luồng | Dữ liệu và điểm nhận | Điểm gọi | Đối chiếu |
| --- | --- | --- | --- |
| D01 · Nói, nhận dạng | Bản ghi và định dạng đến Azure Speech theo cấu hình. Nhánh dự phòng dùng client AI, Gemini có thể nhận audio base64, nhánh tương thích OpenAI dùng tệp âm thanh. Không giới hạn ở transcript. | `M/speaking_repository_impl.dart:372` · `B/SpeakingWorker.java:121` · `B/SpeakingTranscriber.java:61` · `B/SpeakingTranscriber.java:82` · `B/SpeakingAiClient.java:100` · `B/SpeakingAiClient.java:106` · `B/SpeakingAiClient.java:148` | AI01, PR01 |
| D02 · Nói, hội thoại và báo cáo | Gemini hoặc endpoint tương thích OpenAI nhận bối cảnh, mục tiêu, CEFR, các lượt gần đây, câu trả lời và yêu cầu tùy chỉnh để phản hồi, gợi ý, đánh giá lượt và mục tiêu. | `B/SpeakingWorker.java:136` · `B/SpeakingWorker.java:158` · `B/SpeakingWorker.java:182` · `B/SpeakingAiClient.java:162` · `B/SpeakingAiClient.java:169` · `B/CustomScenarioService.java:149` · `B/SpeakingAiClient.java:359` | AI01, AI02 |
| D03 · Phát âm và xếp lớp | Mobile nộp audio. Đường chấm IPA và phát âm đưa byte âm thanh và văn bản mẫu vào Azure. Chính sách nêu xếp lớp xử lý đồng bộ. Chưa chứng minh không lưu tạm hoặc phạm vi lưu tại nhà cung cấp. | `M/placement_test_repository_impl.dart:83` · `M/pronunciation_learning_api.dart:45` · `B/IpaPronunciationServiceImpl.java:70` · `B/PronunciationService.java:57` · `B/AzureAudioAnalysisService.java:69` · `B/privacy-policy.html:38` | AI01, PR02 |
| D04 · Đọc thành tiếng | Azure TTS nhận câu phản hồi, từ, ký hiệu IPA, SSML và lựa chọn giọng. Câu có thể lặp thông tin người dùng. ElevenLabs có tên trong chính sách, chưa xác nhận đang chạy. | `B/SpeakingWorker.java:236` · `B/AzureTtsService.java:56` · `B/IpaTtsService.java:99` · `B/ListeningAudioService.java:56` · `B/VocabularyImportProcessor.java:106` | PR01, PR03 |
| D05 · Tutor, truy vấn và lập chỉ mục | File cá nhân hoặc giáo trình vào dịch vụ tài liệu. Nội dung chia đoạn và truy vấn sang endpoint embedding OpenAI tương thích hoặc Gemini. Tác vụ nền có thể chạy lại. Chưa chứng minh chuyển nguyên file cho LLM. | `M/tutor_repository_impl.dart:371` · `B/TutorDocumentService.java:173` · `B/TutorDocumentService.java:217` · `B/DocumentProcessor.java:220` · `B/KnowledgeIndexer.java:66` · `B/KnowledgeRetriever.java:97` · `B/EmbeddingClient.java:48` · `B/EmbeddingClient.java:57` | AI01, PR02 |
| D06 · Tutor, trả lời và tóm tắt | Câu hỏi, vai trò, ngữ cảnh học, lịch sử, tóm tắt, tiêu đề, trích đoạn tài liệu và kết quả học khi có đi vào prompt. LLM cấu hình OpenAI hoặc Gemini. Hậu kiểm trích dẫn và hành động. | `M/tutor_repository_impl.dart:267` · `B/LearnerSnapshotService.java:36` · `B/TutorPromptBuilder.java:46` · `B/TutorPromptBuilder.java:57` · `B/TutorOrchestrator.java:150` · `B/TutorLlmClient.java:76` · `B/DocumentSummarizer.java:90` · `B/ConversationSummarizer.java:56` · `B/TutorAnswerVerifier.java:46` | AI01, AI02, PR03 |
| D07 · Phản hồi cuối lộ trình | Gemini nhận tên gọi, mục tiêu và kết quả tổng hợp khi phát sinh phản hồi. Cần kiểm tra cả đường tự động. | `B/FinalFeedbackPromptBuilder.java:21` · `B/FinalFeedbackPromptBuilder.java:24` · `B/FinalFeedbackService.java:102` · `B/AiTextService.java:79` | AI01, PR03 |
| D08 · Dự thảo nhận xét khóa học | Gemini nhận tên học viên, khóa, kỳ, số bài nộp đúng và muộn, thiếu, điểm trung bình và hoạt động. Người kích hoạt có thể khác người có dữ liệu. | `B/CourseReviewService.java:191` · `B/AiCourseReviewService.java:68` · `B/AiCourseReviewService.java:101` · `B/AiCourseReviewService.java:107` · `B/AiTextService.java:92` | AI01, PR03 |
| D09 · Tạo nội dung học | Từ, chủ đề, trình độ và đề bài sang Gemini. Từ và chủ đề vào URL tạo hình Pollinations. Âm thanh từ Azure. Không xác nhận PII trong dữ liệu biên soạn nhưng cần cấm nhập thông tin cá nhân và kiểm quyền ảnh. | `B/VocabularyGenerationService.java:70` · `B/VocabularyGenerationService.java:72` · `B/VocabularyGenerationService.java:95` · `B/ImageGenerationService.java:26` · `B/ImageGenerationService.java:37` · `B/SkillExerciseGenerationService.java:152` | IP01, PR01 |
| D10 · Dịch tại thiết bị | ML Kit OnDeviceTranslator dịch Anh–Việt. Không tìm thấy upload văn bản trong hàm này. Cần phân biệt tải mô hình và telemetry SDK. | `M/mlkit_translation_service.dart:32` · `M/mlkit_translation_service.dart:70` · `M/Podfile.lock:15` | IOS01 |
| D11 · Tệp, chat và hệ thống chẩn đoán | Ảnh đã chọn, tệp, tên và đoạn tin, mã thiết bị và chẩn đoán đi qua các luồng riêng. Đây là luồng ngoài AI. Phải đối soát Cloudinary, Firebase và dịch vụ lưu trữ thực tế. | `M/profile_avatar_picker.dart:59` · `B/ChatAttachmentService.java:73` · `B/ChatNotificationService.java:38` · `B/FcmService.java:71` · `M/firebase_crash_sink.dart:49` | PR04, PR01 |

D01–D09 bao phủ các nhóm điểm gọi AI xác định được từ mã, không phải danh sách yêu cầu đã phát ra trong thực tế. Không phát hiện bước kiểm tra phiên bản đồng ý ngay trước các điểm gọi này. Dữ liệu biểu mẫu đăng ký và cho phép micro không chứng minh sự đồng ý riêng cho AI. Phải kiểm tra cả nội dung tự do, tệp chứa thông tin người khác, lập chỉ mục lại, tóm tắt, đánh giá tự động và đường dự phòng. Giới hạn quyền nguồn RAG theo người, lớp và vai trò trước truy hồi. Thử hai lớp khác nhau và một tài khoản đã rời lớp. Kiểm tra vector, tài liệu và bản tóm tắt không thể truy xuất sau khi xóa. Bộ kiểm tra trích dẫn không đủ để chứng minh an toàn nội dung.

**Kiểm kê App Privacy cần xác nhận** gồm thông tin liên hệ, mã người dùng, ảnh, audio, tin nhắn, tệp, prompt, dữ liệu học tập, giao dịch, token thiết bị, tương tác, chẩn đoán và dữ liệu hiệu năng. Đánh giá riêng mục đích, thời gian giữ, liên kết danh tính, chia sẻ cho nhà cung cấp và theo dõi theo định nghĩa của Apple. Chưa phát hiện bằng chứng trực tiếp dùng IDFA hoặc quảng cáo chéo. Sự hiện diện của Firebase không tự quyết định có cần ATT. Nếu có tracking phải kiểm tra trước khi SDK theo dõi. Không đánh dấu “không thu thập” chỉ vì dữ liệu đi qua Backend.

## 5. Phát hiện theo mức ưu tiên

Ba cột hành động thể hiện yêu cầu để xử lý. **Có** là cần cho biện pháp đề xuất, **Tùy** phụ thuộc kết quả kiểm tra hay nơi phân phối, **Không** là riêng mục đó không yêu cầu. Mọi trạng thái áp dụng cho mã đã chỉ rõ hoặc bằng chứng vận hành ghi kèm.

### P0

#### AI01 · Chia sẻ dữ liệu cho AI · FAIL

[5.1.2(i), 5.1.1(ii)](https://developer.apple.com/app-store/review/guidelines/) · [App Privacy](https://developer.apple.com/app-store/app-privacy-details/) · Mobile, Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Có | Có | Có |

- **Bằng chứng** — Trang đăng ký dẫn đến điều khoản và chính sách. Luồng nói gửi âm thanh, dịch vụ nhận xét ghép tên thật và kết quả vào prompt. Không tìm thấy bước đồng ý riêng cho AI hoặc kiểm tra quyền trước khi gửi, kể cả việc nền và nhà cung cấp dự phòng.
- **Nguồn** — `M/registration_legal_notice.dart:60` · `M/speaking_repository_impl.dart:372` · `B/SpeakingTranscriber.java:82` · `B/SpeakingAiClient.java:106` · `B/AiCourseReviewService.java:68` · `B/AiCourseReviewService.java:107` · `B/TutorOrchestrator.java:150`
- **Lý do có thể bị từ chối** — Apple yêu cầu thông báo rõ nơi nhận và cho phép trước khi chia sẻ dữ liệu cá nhân với AI bên thứ ba. Quyền micro chỉ cấp quyền thu âm.
- **Khắc phục** — Xin phép có giải thích theo mục đích trước lần gửi đầu, gồm bên nhận dự phòng. Lưu phiên bản quyết định theo tài khoản, cho rút trong Cài đặt và kiểm tra lại ở máy chủ trước mọi tác vụ, kể cả tài liệu và nhận xét.
- **Xác minh** — Dùng dữ liệu giả. Đo tại cổng ra khi chưa chọn, từ chối, chấp nhận, đổi tài khoản và rút quyền giữa hàng đợi. Ngoài phạm vi đã đồng ý phải có 0 lần gửi.

#### UG01 · Chat và nội dung người dùng · FAIL

[1.2](https://developer.apple.com/app-store/review/guidelines/) · Mobile, Backend, Web, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Có | Có | Có |

- **Bằng chứng** — Chat cá nhân và nhóm cho gửi nội dung và tệp. Có giới hạn quan hệ, thành viên, kích thước và định dạng, thao tác sửa, thu hồi và khóa tài khoản quản trị. Không thấy lọc nội dung phản cảm trước khi đăng, báo cáo tin hoặc chặn người quấy rối trong luồng này. Có địa chỉ hỗ trợ.
- **Nguồn** — `M/chat_routes.dart:11` · `M/chat_repository_impl.dart:262` · `B/ChatAccessService.java:42` · `B/ChatService.java:335` · `B/ChatService.java:381` · `B/ChatAttachmentService.java:41` · `W/ChatMessageActions.tsx:7` · `W/UserManagementPage.tsx:195` · `B/support.html:24`
- **Lý do có thể bị từ chối** — Thiếu các biện pháp bắt buộc của 1.2 trên luồng chia sẻ. Quản trị khóa thủ công chưa giải quyết báo cáo trực tiếp và phòng ngừa lạm dụng.
- **Khắc phục** — Thêm lọc trước phát, báo cáo tin, hồ sơ, tệp và kết quả AI, chặn ở máy chủ, hàng đợi kiểm duyệt, thời hạn xử lý và đầu mối công khai. Giữ nguyên hạn chế truy cập lớp.
- **Xác minh** — Hai tài khoản thử chat riêng, nhóm, gửi tệp, báo cáo, chặn, thử lại qua API và push. Kiểm tra quản trị nhận và xử lý báo cáo.

### P1

#### PR01 · Chính sách và bên xử lý · RISK

[5.1.1(i), 5.1.2(i)](https://developer.apple.com/app-store/review/guidelines/) · [App Privacy](https://developer.apple.com/app-store/app-privacy-details/) · Backend, Operations, App Store Connect

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Không | Có | Có |

- **Bằng chứng** — Chính sách nêu Azure, Gemini, Firebase cho push, Cloudinary và ElevenLabs. Cấu hình còn cho phép OpenAI cho Tutor, âm thanh thô cho Gemini và Crashlytics. Chưa thấy mô tả đủ các luồng này, cách rút đồng ý hoặc thời hạn cho tệp và vector.
- **Nguồn** — `B/privacy-policy.html:50` · `B/privacy-policy.html:53` · `B/privacy-policy.html:54` · `B/privacy-policy.html:68` · `B/application.yaml:424` · `B/SpeakingAiClient.java:106` · `M/firebase_crash_sink.dart:36`
- **Lý do có thể bị từ chối** — Danh sách công khai có thể khác bên xử lý được bật và mục đích thực tế.
- **Khắc phục** — Chốt cấu hình thực tế và hợp đồng lưu trữ, cập nhật loại dữ liệu, bên nhận, thời gian, xóa và rút quyền. Đồng bộ chính sách và nhãn App Privacy.
- **Xác minh** — So sánh lưu lượng bản release với chính sách công khai và thông tin trên Store cho từng tính năng.

#### PR02 · Xóa tài khoản và dữ liệu liên kết · RISK

[5.1.1(v), 5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/) · [Xóa tài khoản](https://developer.apple.com/support/offering-account-deletion-in-your-app/) · Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Không | Có | Có |

- **Bằng chứng** — Có yêu cầu xóa trong app, vô hiệu hóa, ẩn danh, thu hồi token và tác vụ dọn dữ liệu. Nhánh purge giữ dòng users. Danh sách SQL chưa thấy xử lý trực tiếp chat, hội thoại Tutor và các đoạn tài liệu liên quan. ON DELETE CASCADE phụ thuộc vào xóa dòng cha.
- **Nguồn** — `M/settings_account_content.dart:192` · `B/AccountDeletionService.java:84` · `B/AccountDeletionScheduler.java:59` · `B/AccountDataPurgeService.java:25` · `B/AccountDataPurgeService.java:116` · `B/AccountDataPurgeService.java:159` · `B/V112__teacher_student_chat.sql:21` · `B/V137__ai_tutor.sql:17` · `B/privacy-policy.html:68`
- **Lý do có thể bị từ chối** — Nội dung cá nhân có thể còn liên kết sau khi yêu cầu hoàn tất. Chưa xác minh quy tắc dọn khác và nghĩa vụ lưu trữ.
- **Khắc phục** — Lập bản đồ khóa ngoại, dọn hoặc ẩn danh dữ liệu dẫn xuất, bản sao và tệp. Giải thích phần giữ theo luật, thời hạn và thông báo hoàn tất.
- **Xác minh** — Tạo dữ liệu đánh dấu trên staging, xóa trong app, chờ worker, đối soát DB, blob, chỉ mục, push, cache và thông tin còn giữ.

#### PR03 · Tối thiểu hóa dữ liệu AI · RISK

[5.1.1(iii), 5.1.2(i)](https://developer.apple.com/app-store/review/guidelines/) · Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Không | Có | Có |

- **Bằng chứng** — Tên học viên, tên khóa, kết quả và lịch sử có thể đi vào prompt. Phần nhận xét cuối lộ trình dùng tên gọi. Tutor giới hạn độ dài nhưng vẫn kèm nội dung tự do.
- **Nguồn** — `B/AiCourseReviewService.java:68` · `B/AiCourseReviewService.java:101` · `B/FinalFeedbackPromptBuilder.java:24` · `B/TutorPromptBuilder.java:57` · `B/SpeakingAiClient.java:169`
- **Lý do có thể bị từ chối** — Tên trực tiếp hiếm khi cần cho thao tác chấm điểm. Văn bản tự do có thể chứa thông tin người khác.
- **Khắc phục** — Dùng ký hiệu thay tên và điền tên cục bộ khi hiển thị, giảm lịch sử, che định danh, tách mục đích và rà chính sách huấn luyện của nhà cung cấp.
- **Xác minh** — Gửi mẫu có tên, email giả và số giả, kiểm tra payload đã khử định danh kể cả retry và fallback.

#### AI02 · An toàn phản hồi AI · RISK

[1.1, 1.2, 4.7.1](https://developer.apple.com/app-store/review/guidelines/) · Mobile, Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Có | Có | Có |

- **Bằng chứng** — Có giới hạn yêu cầu, rà trích dẫn và hành động, chỉ dẫn kịch bản và phát từng phần. Chưa xác nhận lọc an toàn độc lập cho mọi đầu vào, đoạn phát và lời thoại trước TTS.
- **Nguồn** — `B/TutorAnswerVerifier.java:46` · `B/TutorChatService.java:161` · `B/TutorOrchestrator.java:150` · `B/AnswerStream.java:49` · `B/SpeakingAiClient.java:325` · `B/SpeakingWorker.java:136`
- **Lý do có thể bị từ chối** — Phản hồi không phù hợp có thể tới người học trước khi hậu kiểm. Cần xác định phạm vi chatbot theo 4.7.
- **Khắc phục** — Chặn nội dung nguy hại trước hiển thị và đọc, có phản hồi an toàn khi dịch vụ lỗi. Dùng cùng cơ chế tiếp nhận báo cáo UG01.
- **Xác minh** — Kiểm thử bộ tình huống an toàn song ngữ đã duyệt, đầu vào tài liệu và luồng phát dở, kiểm tra bản ghi đã ẩn dữ liệu.

#### IP01 · Giấy phép học liệu · RISK

[5.2.1, 5.2.2, 2.3.9](https://developer.apple.com/app-store/review/guidelines/) · Backend, Web, Operations, App Store Connect

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Tùy | Có |

- **Bằng chứng** — Migration gắn ảnh ARASAAC và ghi CC BY-NC-SA 4.0. V172 loại trừ ảnh đó khỏi đợt dọn. Có sản phẩm trả phí. Chưa có chứng cứ về phạm vi dùng thực tế hoặc giấy phép riêng.
- **Nguồn** — `B/V168__vocabulary_arasaac_images.sql:6` · `B/V168__vocabulary_arasaac_images.sql:385` · `B/V172__clear_shared_and_unlicensed_vocabulary_images.sql:9` · `W/ContentSourcesPage.tsx:27`
- **Lý do có thể bị từ chối** — Điều khoản phi thương mại có thể không bao phủ cách phân phối hiện tại. Ghi nguồn không tự cấp quyền thương mại.
- **Khắc phục** — Kiểm kê ảnh, từ điển, bài đọc, âm thanh, tài liệu giáo viên và hình trên Store. Xin quyền hoặc thay tài sản không đủ quyền, hoàn thiện ghi công và chia sẻ tương tự.
- **Xác minh** — Đối chiếu từng nguồn đang phát hành với giấy phép, hồ sơ cho phép và nơi hiển thị ghi công. Kiểm tra cả cache và ảnh chụp.

#### PR04 · Nội dung push riêng tư · RISK

[4.5.4, 5.1.2(i)](https://developer.apple.com/app-store/review/guidelines/) · Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Có | Có |

- **Bằng chứng** — Push ngoại tuyến đưa tên người gửi vào tiêu đề và tối đa 100 ký tự tin vào nội dung. Có yêu cầu quyền thông báo hệ thống.
- **Nguồn** — `B/ChatEventListener.java:46` · `B/ChatNotificationService.java:35` · `B/ChatNotificationService.java:38` · `B/ChatNotificationService.java:51` · `B/FcmService.java:70` · `M/firebase_push_gateway.dart:81`
- **Lý do có thể bị từ chối** — Nội dung cá nhân có thể xuất hiện trên màn hình khóa và đi qua hạ tầng push.
- **Khắc phục** — Mặc định gửi thông báo chung, tải nội dung sau xác thực. Kiểm tra cách tắt thông báo và đồng ý riêng nếu có tiếp thị.
- **Xác minh** — Thử màn hình khóa, đăng xuất, chuyển tài khoản, từ chối quyền và tắt push. Không để nội dung riêng tư hoặc token cũ nhận sai người.

#### PR05 · Trẻ vị thành niên và xếp hạng tuổi · UNVERIFIED

[5.1.4, 2.3.6, 1.3](https://developer.apple.com/app-store/review/guidelines/) · [Khai báo độ tuổi](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/) · Mobile, Backend, Operations, App Store Connect

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Tùy | Có |

- **Bằng chứng** — Có tài khoản học viên, chat, AI và âm thanh. Chưa có mục tiêu độ tuổi chính thức, bảng hỏi, danh mục Kids hoặc bằng chứng kiểm soát phù hợp từng thị trường.
- **Nguồn** — `M/register_page.dart:275` · `M/chat_routes.dart:24` · `B/TutorController.java:62` · `M/speaking_repository_impl.dart:372`
- **Lý do có thể bị từ chối** — Khai báo độ tuổi hoặc chia sẻ dữ liệu trẻ em có thể không phù hợp đối tượng thực tế.
- **Khắc phục** — Xác định đối tượng, quốc gia, chức năng trò chuyện và UGC. Đánh giá đồng ý của người giám hộ và hạn chế SDK khi áp dụng.
- **Xác minh** — Đối chiếu Age Ratings, Kids Category, ngôn ngữ marketing và thử tài khoản thuộc từng nhóm tuổi được hỗ trợ.

#### IAP01 · Tải gói và mua trên iPad · UNVERIFIED

[2.1(b), 3.1.1](https://developer.apple.com/app-store/review/guidelines/) · [Thuê bao tự gia hạn](https://developer.apple.com/app-store/subscriptions/) · [StoreKit](https://developer.apple.com/documentation/storekit/) · Mobile, Backend, Operations, App Store Connect

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Tùy | Có |

- **Bằng chứng** — Bản bị từ chối báo lỗi tải gói. Mã hiện tại tách đọc ai-usage và danh mục, giới hạn retry, có đường tải lại. Chưa có HTTP và StoreKit log từ máy duyệt, cùng tài khoản trên iPhone chỉ chứng minh đọc thành công lúc khác.
- **Nguồn** — `M/app_en.arb:780` · `M/billing_copy.dart:27` · `M/billing_cubit.dart:506` · `M/billing_cubit.dart:563` · `M/billing_repository_impl.dart:252` · `B/MySpeakingScenarioController.java:77` · `B/PlanUsageService.java:33` · `M/premium_page_test.dart:140`
- **Lý do có thể bị từ chối** — Chưa thể xác nhận người duyệt mua được. Lỗi ủy quyền, quota, cấu trúc JSON, timeout hoặc storefront đều cần log riêng.
- **Khắc phục** — Gắn số build với SHA và thời điểm UTC có múi giờ nguồn. Đối chiếu request ID ẩn danh, trạng thái API và danh sách ID StoreKit. Dùng tài khoản duyệt hợp lệ.
- **Xác minh** — Thử ma trận iPhone và iPad tiếng Anh, Việt. Từ đăng nhập mới đến mua, xác minh, hiển thị giá và khôi phục. Giả lập lỗi từng nguồn trên staging.

#### IAP02 · Sản phẩm và vòng đời thuê bao · UNVERIFIED

[3.1.2(a), 3.1.2(b), 3.1.1](https://developer.apple.com/app-store/review/guidelines/) · [Thuê bao tự gia hạn](https://developer.apple.com/app-store/subscriptions/) · [StoreKit](https://developer.apple.com/documentation/storekit/) · App Store Connect, Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Tùy | Có |

- **Bằng chứng** — Backend trả ID từ DB, V169 sửa pro_max cũ cho PRO_MAX. Mobile dùng giá StoreKit và quy ước P1M cho cả hai gói. Chưa có payload được ủy quyền hoặc cấu hình Connect.
- **Nguồn** — `B/V159__apple_app_store_product_ids.sql:9` · `B/V169__correct_apple_pro_max_product_id.sql:4` · `B/AppStoreBillingService.java:56` · `M/apple_billing_store.dart:105` · `M/apple_billing_store.dart:138` · `M/apple_billing_store.dart:140` · `M/bootstrap.dart:170`
- **Lý do có thể bị từ chối** — Sai ID, kỳ, nhóm, xếp hạng, vùng bán, hợp đồng hoặc trạng thái duyệt có thể làm mất giá hay hiển thị sai thời hạn.
- **Khắc phục** — Xác nhận premium và promax là thuê bao tự gia hạn một tháng trong cùng nhóm, đúng cấp và vùng. Kiểm tra Paid Apps Agreement, thuế, ngân hàng và gắn hai sản phẩm vào lần gửi.
- **Xác minh** — So sánh ID từ API với Connect và queryProductDetails. Mua, gia hạn, đổi cấp hai chiều, hết hạn, hoàn tiền và thu hồi trên Sandbox.

#### IAP03 · EULA và metadata thuê bao · UNVERIFIED

[3.1.2(c), 2.3.2](https://developer.apple.com/app-store/review/guidelines/) · [Metadata từng phiên bản](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) · [Thuê bao tự gia hạn](https://developer.apple.com/app-store/subscriptions/) · App Store Connect

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Không | Không | Có |

- **Bằng chứng** — Có thông tin gia hạn, khôi phục, điều khoản và riêng tư trong app. Trang điều khoản dẫn EULA chuẩn. Chưa xem được mô tả từng ngôn ngữ và trường License Agreement của bản nộp.
- **Nguồn** — `M/premium_page.dart:424` · `M/premium_page.dart:432` · `M/premium_page.dart:452` · `M/premium_page.dart:458` · `M/app_en.arb:771` · `B/terms-of-service.html:50`
- **Lý do có thể bị từ chối** — Đường dẫn trong app chưa chứng minh metadata Store đã đủ sau lần từ chối.
- **Khắc phục** — Nếu dùng EULA chuẩn, thêm URL Apple trực tiếp vào mô tả bản địa hóa. Nếu dùng thỏa thuận riêng, cấu hình đúng trường. Điền URL riêng tư, tên, giá, chu kỳ, quyền lợi, ảnh duyệt IAP.
- **Xác minh** — Mở cả hai bản địa hóa trong Connect, nhấn các URL khi chưa đăng nhập và kiểm tra từng sản phẩm đính kèm.

#### IAP04 · Quyền thử nghiệm sau mua · RISK

[2.1(b), 3.1.2(a)](https://developer.apple.com/app-store/review/guidelines/) · [StoreKit](https://developer.apple.com/documentation/storekit/) · Mobile, Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Tùy | Có |

- **Bằng chứng** — Sandbox có kết quả verify và nhãn riêng, máy chủ bỏ qua cấp gói thật. Quyền sử dụng đọc kế hoạch thật. Chưa thấy quyền thử nghiệm tương ứng trên các API dùng tính năng trả phí.
- **Nguồn** — `B/StoreSubscriptionSync.java:161` · `B/StoreSubscriptionSync.java:198` · `B/UserSubscriptionRepository.java:135` · `M/billing_cubit.dart:82` · `M/billing_cubit.dart:91` · `B/PlanAccessService.java:30` · `B/PlanUsageService.java:33`
- **Lý do có thể bị từ chối** — Người duyệt có thể thấy gói đã xác minh nhưng vẫn bị giới hạn Basic, nhất là khi khởi động lại. Chưa thử mua thực.
- **Khắc phục** — Kiểm tra quyền sau verify. Nếu thiếu, thiết kế phạm vi quyền thử có thời hạn do máy chủ xác minh, tách khỏi Production, không dựa cờ client hoặc nhận diện reviewer.
- **Xác minh** — Mua thử rồi dùng tính năng vượt hạn mức Basic, mở lại, restore, đổi tài khoản, chờ hết hạn và kiểm tra quyền thật không đổi.

#### IAP05 · Chủ sở hữu và giao dịch dở · UNVERIFIED

[3.1.1, 2.1(b), 1.6](https://developer.apple.com/app-store/review/guidelines/) · [StoreKit](https://developer.apple.com/documentation/storekit/) · Mobile, Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Tùy | Có |

- **Bằng chứng** — Có kiểm tra phiên, so mã chủ, xác minh chữ ký và khóa duy nhất theo store và tham chiếu. Mã 7005 vẫn được giữ. Không có bằng chứng thực nghiệm khi StoreKit gửi callback muộn hoặc khởi động lại.
- **Nguồn** — `M/billing_cubit.dart:219` · `M/billing_cubit.dart:259` · `M/billing_cubit.dart:405` · `M/billing_cubit.dart:419` · `M/billing_cubit.dart:458` · `M/billing_cubit.dart:601` · `B/AppStoreBillingService.java:84` · `B/StoreSubscription.java:20` · `B/AppStoreJwsVerifier.java:104`
- **Lý do có thể bị từ chối** — Mua lặp hoặc khôi phục nhầm tài khoản làm giao dịch không sử dụng được.
- **Khắc phục** — Thực hiện A–H bên dưới. Xác nhận salt ổn định, chuỗi tin cậy và thông báo máy chủ hai môi trường. Không chuyển chủ để xử lý 7005.
- **Xác minh** — Ghi trạng thái trước và sau khi đổi tài khoản, số lần verify và finish, quyền của mỗi tài khoản và việc chặn mua không phù hợp.

#### OPS01 · Bản nhị phân gửi duyệt · UNVERIFIED

[2.1(a), 2.5.1, 2.5.19](https://developer.apple.com/app-store/review/guidelines/) · [Yêu cầu nộp và SDK](https://developer.apple.com/news/upcoming-requirements/) · App Store Connect, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Có | Không | Có |

- **Bằng chứng** — Staging cùng cây nguồn đã bỏ qua Publish TestFlight. Workflow iOS có điều kiện và dùng main_production.dart. Không có mã build bị từ chối, archive hoặc hồ sơ ký.
- **Nguồn** — `M/ci.yml:306` · `M/ci.yml:311` · `M/ci.yml:352` · `M/testflight.sh:14` · `M/testflight.sh:17` · `M/project.pbxproj:545`
- **Lý do có thể bị từ chối** — Sửa trong mã chưa xác nhận đã đến App Review. Bản cũ có thể còn Google Login hoặc lỗi tải gói.
- **Khắc phục** — Đối chiếu archive, SDK, ký, build, SHA, cấu hình môi trường, cờ tính năng và bản được chọn trong Connect. Dùng bản đã sửa khi gửi lại.
- **Xác minh** — Đọc thông tin bản cài, số build thực của Xcode, Bundle ID, quyền ký và log phát hành. Xác nhận không có chức năng ẩn hoặc thay đổi dành riêng người duyệt.

#### IOS01 · Privacy manifest, SDK và nhãn dữ liệu · UNVERIFIED

[2.5.1, 5.1.1(i), 5.1.2(i)](https://developer.apple.com/app-store/review/guidelines/) · [Privacy manifests](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files) · [API cần lý do](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api) · [Yêu cầu SDK bên thứ ba](https://developer.apple.com/support/third-party-SDK-requirements/) · [App Privacy](https://developer.apple.com/app-store/app-privacy-details/) · Mobile, App Store Connect, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Không | Có |

- **Bằng chứng** — Không tìm thấy PrivacyInfo.xcprivacy do Runner quản lý trong Git. Có manifest trong một số plugin của cache, Flutter tích hợp cả Swift Package Manager và Pods. Chưa có báo cáo tổng hợp archive và App Privacy.
- **Nguồn** — `M/Podfile:26` · `M/Podfile.lock:13` · `M/project.pbxproj:15` · `M/pubspec.lock:484` · `M/pubspec.lock:1544` · `M/firebase_crash_sink.dart:36`
- **Lý do có thể bị từ chối** — Có thể thiếu lý do hợp lệ cho API, chữ ký SDK bắt buộc hoặc khai báo dữ liệu. Thiếu file tại Runner riêng lẻ chưa đủ kết luận.
- **Khắc phục** — Sinh Privacy Report từ archive thật, kiểm kê API và SDK trực tiếp, bắc cầu, xác minh lý do và chữ ký, đối chiếu App Privacy, ATT nếu có tracking.
- **Xác minh** — Kiểm tra từng bundle trong IPA, cảnh báo ITMS và từng mục thu thập, liên kết, theo dõi. Không thêm lý do khi chưa xác định hành vi.

#### META01 · Trang sản phẩm và quyền truy cập duyệt · UNVERIFIED

[2.3, 2.3.1(a), 2.3.3, 2.3.7, 5.6.2](https://developer.apple.com/app-store/review/guidelines/) · [Metadata từng phiên bản](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) · App Store Connect, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Không | Không | Có |

- **Bằng chứng** — Chưa có bộ ảnh iPhone, iPad, mô tả, tài khoản demo, ghi chú, thông tin liên hệ và lãnh thổ hiện hành trong Connect.
- **Nguồn** — `M/pubspec.yaml:19` · `M/app_router.dart:291` · `M/app_router.dart:358` · `B/support.html:24`
- **Lý do có thể bị từ chối** — Ảnh sai chức năng, bản địa hóa thiếu, reviewer gặp OTP hoặc thiếu quyền có thể làm gián đoạn duyệt.
- **Khắc phục** — Soạn ghi chú mô tả đường vào từng chức năng, tài khoản ổn định, quyền học thử và dữ liệu mẫu hợp pháp. Gửi thông tin đăng nhập duy nhất qua kênh riêng của Connect.
- **Xác minh** — Thử từ cài mới ngoài mạng nội bộ, xác nhận không cần người vận hành hỗ trợ và không bật tính năng ẩn.

### P2

#### SEC01 · Dữ liệu trong nhật ký · RISK

[1.6, 5.1.1(ii)](https://developer.apple.com/app-store/review/guidelines/) · Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Không | Có | Có |

- **Bằng chứng** — Mobile che trường giao dịch. Một số nhánh lỗi AI ở máy chủ ghi thông điệp ngoại lệ và mã phiên kỹ thuật.
- **Nguồn** — `B/AiTextService.java:115` · `B/AiTextService.java:125` · `B/SpeakingWorker.java:75` · `M/network_log_formatter.dart:38`
- **Lý do có thể bị từ chối** — Ngoại lệ HTTP có thể chứa dữ liệu từ phía nhà cung cấp. Chưa có chứng cứ rò rỉ thực tế.
- **Khắc phục** — Chỉ ghi mã lỗi, thời gian và mã tương quan không định danh, lọc log trước khi chuyển hệ thống quan sát.
- **Xác minh** — Dùng dữ liệu giả gây lỗi mạng và phản hồi sai cấu trúc trên staging, rà log, phạm vi truy cập và thời hạn lưu.

#### IOS02 · Chế độ chạy nền · RISK

[2.5.4, 2.5.16](https://developer.apple.com/app-store/review/guidelines/) · Mobile

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Không | Không |

- **Bằng chứng** — Khai báo fetch và remote-notification. Chưa xác định nhu cầu fetch độc lập trong Runner. Plugin có thể xử lý một phần vòng đời.
- **Nguồn** — `M/Info.plist:9` · `M/AppDelegate.swift:14` · `M/firebase_push_gateway.dart:81`
- **Lý do có thể bị từ chối** — Khai báo chạy nền không tương ứng chức năng dễ bị hỏi khi duyệt.
- **Khắc phục** — Đối chiếu tác vụ thực và khả năng nền mà plugin cần, bỏ chế độ không dùng nếu xác nhận thừa.
- **Xác minh** — Thử nhận push tiền cảnh, nền và khi tắt app, kiểm tra thời gian tác vụ và mức dùng pin.

#### IOS03 · Quyền micro, ảnh và tài liệu · RISK

[2.5.14, 5.1.1(ii), 2.5.15](https://developer.apple.com/app-store/review/guidelines/) · [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) · Mobile

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Có | Không | Không |

- **Bằng chứng** — Purpose string tiếng Anh nói về phát âm. Micro còn dùng cho hội thoại và đánh giá. Chọn ảnh dùng thư viện, chưa thấy lời gọi camera. Cần kiểm tra thông báo trên thiết bị tiếng Việt.
- **Nguồn** — `M/Info.plist:93` · `M/Info.plist:95` · `M/permission_repository_impl.dart:31` · `M/profile_avatar_picker.dart:59` · `M/tutor_repository_impl.dart:371`
- **Lý do có thể bị từ chối** — Mô tả ngắn có thể chưa giải thích đủ mục đích và bản địa hóa. Thông báo hệ thống không thay cho đồng ý AI.
- **Khắc phục** — Mở rộng mô tả theo luồng, bản địa hóa, chỉ xin khi thao tác và cho phép từ chối. Chỉ bổ sung camera nếu thực sự sử dụng.
- **Xác minh** — Thử từ chối, thu hồi, ảnh hạn chế, Files và iCloud, chỉ báo thu âm khi xoay màn hình và chuyển nền.

#### DEL01 · Xóa khi còn thuê bao Apple · RISK

[5.1.1(v), 3.1.2(c)](https://developer.apple.com/app-store/review/guidelines/) · [Xóa tài khoản](https://developer.apple.com/support/offering-account-deletion-in-your-app/) · Mobile, Backend, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Có | Tùy | Có |

- **Bằng chứng** — Hộp thoại giải thích đăng xuất khi xóa. Tác vụ nhắc việc dừng thanh toán Google. Chưa thấy hướng dẫn dừng gia hạn Apple ở bước này.
- **Nguồn** — `M/show_delete_account_confirmation.dart:28` · `M/app_en.arb:913` · `B/AccountDeletionScheduler.java:57` · `M/billing_cubit.dart:772`
- **Lý do có thể bị từ chối** — Xóa tài khoản có thể vẫn còn thu tiền qua Apple, người học mất đường quản lý trong app.
- **Khắc phục** — Nhắc riêng người có thuê bao Apple và dẫn tới quản lý thuê bao trước bước xác nhận. Vẫn cho phép xóa ngay.
- **Xác minh** — Kiểm tra xóa khi còn gói và khi không có gói, kiểm tra hủy gia hạn tại Apple độc lập với yêu cầu xóa.

#### OPS02 · Xuất khẩu và thị trường · UNVERIFIED

[5.2, 5.6.2](https://developer.apple.com/app-store/review/guidelines/) · [Tuân thủ xuất khẩu](https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance/) · App Store Connect, Operations

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Không | Có |

- **Bằng chứng** — Có khai báo không dùng mã hóa ngoài diện miễn. Chưa kiểm kê thư viện mã hóa cuối cùng và hồ sơ xuất khẩu, giấy phép từng nước.
- **Nguồn** — `M/Info.plist:36` · `M/secure_storage_service.dart:8` · `M/build_config.dart:38`
- **Lý do có thể bị từ chối** — Sai phân loại hoặc thiếu hồ sơ có thể chặn phát hành ở một số vùng. Đây là yêu cầu Connect bổ sung.
- **Khắc phục** — Đối chiếu thuật toán trong IPA với bảng hỏi mã hóa, phạm vi phân phối, tư cách nhà cung cấp và nghĩa vụ theo khu vực.
- **Xác minh** — Lưu phân loại và bằng chứng miễn hoặc tài liệu được yêu cầu cho từng thị trường, xác nhận trạng thái Connect.

### P3

#### UX01 · Khả năng đọc và tiếp cận trên iPad · UNVERIFIED

[2.4.1, 5.6.4](https://developer.apple.com/app-store/review/guidelines/) · [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) · Mobile

| Build iOS mới | Triển khai Backend | Cấu hình thủ công |
| --- | --- | --- |
| Tùy | Không | Không |

- **Bằng chứng** — Có hỗ trợ iPad và kiểm thử widget. Chưa đo thao tác VoiceOver, Dynamic Type, cửa sổ hẹp hoặc xoay thiết bị trong lúc mua.
- **Nguồn** — `M/project.pbxproj:525` · `M/Info.plist:86` · `M/premium_page.dart:120` · `M/premium_page_test.dart:140`
- **Lý do có thể bị từ chối** — Có thể khó đọc bảng gói hoặc khó tiếp cận nút khôi phục.
- **Khắc phục** — Kiểm tra thứ tự đọc, nhãn giá, mục tiêu chạm và cuộn khi phóng to chữ.
- **Xác minh** — Thử VoiceOver, cỡ chữ lớn, ngang dọc, chia đôi màn hình và bàn phím ngoài.

## 6. Kết quả quét tĩnh

| Script | Exit | Tín hiệu | Đối chiếu |
| --- | --- | --- | --- |
| `scan_consent_compliance.py` | 0 | 0 | Không nhận dạng được việc truyền prompt từ backend. |
| `scan_iap_compliance.py` | 0 | 2 | Hai cảnh báo MEDIUM là mã OTP, không mở khóa nội dung. |
| `scan_login_compliance.py` | 0 | 0 | OAuth dùng trình duyệt. Rà thủ công cả UI, BLoC và callback tại S01. |
| `scan_placeholder_content.py` | 0 | 4 | Ba TODO nghiệp vụ, một chuỗi giữ chỗ còn trong nguồn. Xem S06. |
| `scan_privacy_compliance.py` | 1 | 1 | HIGH tại profile_avatar_picker.dart:3. Đã đối chiếu dòng 59 chọn gallery và Info.plist:95, chưa chứng minh cần camera. |
| `scan_review_prompt_compliance.py` | 0 | 1 | INFO về API đánh giá. Không thấy ép đánh giá để học. |
| `scan_ugc_moderation.py` | 1 | 1 | HIGH tại chat_routes.dart. Rà server và hai client xác nhận UG01. |

Đã cài và đọc [app-store-review](https://github.com/safaiyeh/app-store-review-skill/tree/7197cff003728b660542b37d6b6d0167fe2ec1ed) và [apple-appstore-compliance-checker](https://github.com/danieleborghe/apple-appstore-compliance-checker-skill/tree/9023ccf7970d9d290d18797d5d9c2540f2ff33e5). Đối chiếu 5 nhóm quy tắc của bộ thứ nhất, các tệp tham chiếu và mã nguồn của 7 scanner bộ thứ hai, gồm kiểm tra import, lời gọi và nơi ghi bằng AST. Chạy cục bộ, chuyển đầu ra JSON sang bộ nhớ. Không gửi nội dung dự án ra dịch vụ phân tích. Bản quy định đi kèm bộ thứ hai ghi 08/06/2026, ưu tiên trang Apple ngày 16/10/2026. Hai scanner IAP và placeholder báo phạm vi 676 tệp Dart. Mã thoát 1 là cảnh báo cần phân loại. Các con số quét không phải số vi phạm.

## 7. Ma trận điều khoản

Mỗi hàng tương ứng một nhãn quy định. Liên kết mở nhóm trên trang Apple. Mã ở cột đối chiếu dẫn về chứng cứ, phát hiện và bước kiểm tra. Những mục không áp dụng căn cứ kiểm kê tính năng, cấu hình iOS, phụ thuộc và tuyến. Phải đánh giá lại khi phạm vi thay đổi.

### 1. An toàn

| Mục | Trạng thái | Đối chiếu | Cơ sở |
| --- | --- | --- | --- |
| [1.1](https://developer.apple.com/app-store/review/guidelines/#1.1) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.1.1](https://developer.apple.com/app-store/review/guidelines/#1.1.1) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.1.2](https://developer.apple.com/app-store/review/guidelines/#1.1.2) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.1.3](https://developer.apple.com/app-store/review/guidelines/#1.1.3) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.1.4](https://developer.apple.com/app-store/review/guidelines/#1.1.4) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.1.5](https://developer.apple.com/app-store/review/guidelines/#1.1.5) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.1.6](https://developer.apple.com/app-store/review/guidelines/#1.1.6) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.1.7](https://developer.apple.com/app-store/review/guidelines/#1.1.7) | RISK | AI02, UG01 | Chưa bao phủ đầu ra AI và nội dung tự do về kỳ thị, bạo lực, hành vi nguy hiểm, tình dục, tôn giáo, tin sai và trục lợi sự kiện. Không khẳng định đã có nội dung vi phạm. |
| [1.2](https://developer.apple.com/app-store/review/guidelines/#1.2) | FAIL | UG01, AI02 | Thiếu cơ chế lọc, báo cáo và chặn trong luồng chia sẻ. Đã có kênh hỗ trợ. |
| [1.2.1](https://developer.apple.com/app-store/review/guidelines/#1.2.1) | UNVERIFIED | PR05, UG01 | Cần phân định học liệu do giáo viên tạo với nền tảng creator và kiểm tra giới hạn tuổi khi áp dụng. |
| [1.2.1(a)](https://developer.apple.com/app-store/review/guidelines/#1.2.1) | UNVERIFIED | PR05, UG01 | Cần phân định học liệu do giáo viên tạo với nền tảng creator và kiểm tra giới hạn tuổi khi áp dụng. |
| [1.3](https://developer.apple.com/app-store/review/guidelines/#1.3) | UNVERIFIED | PR05 | Không xem được trạng thái Kids Category. |
| [1.4](https://developer.apple.com/app-store/review/guidelines/#1.4) | RISK | AI02 | Kiểm tra phản hồi không cổ súy hành vi nguy hiểm kể cả đóng vai. |
| [1.4.1](https://developer.apple.com/app-store/review/guidelines/#1.4.1) | NOT APPLICABLE | — | Không có chẩn đoán, liều thuốc, quảng bá chất bị kiểm soát hay điểm kiểm tra giao thông. |
| [1.4.2](https://developer.apple.com/app-store/review/guidelines/#1.4.2) | NOT APPLICABLE | — | Không có chẩn đoán, liều thuốc, quảng bá chất bị kiểm soát hay điểm kiểm tra giao thông. |
| [1.4.3](https://developer.apple.com/app-store/review/guidelines/#1.4.3) | NOT APPLICABLE | — | Không có chẩn đoán, liều thuốc, quảng bá chất bị kiểm soát hay điểm kiểm tra giao thông. |
| [1.4.4](https://developer.apple.com/app-store/review/guidelines/#1.4.4) | NOT APPLICABLE | — | Không có chẩn đoán, liều thuốc, quảng bá chất bị kiểm soát hay điểm kiểm tra giao thông. |
| [1.4.5](https://developer.apple.com/app-store/review/guidelines/#1.4.5) | RISK | AI02 | Kiểm tra phản hồi không cổ súy hành vi nguy hiểm kể cả đóng vai. |
| [1.5](https://developer.apple.com/app-store/review/guidelines/#1.5) | UNVERIFIED | META01 | Trang hỗ trợ mở được. Chưa kiểm chứng hộp thư và đầu mối trong Connect. |
| [1.6](https://developer.apple.com/app-store/review/guidelines/#1.6) | RISK | PR02, PR04, SEC01, IAP05 | Cần rà riêng tư push, quyền tệp và dữ liệu sau khi xóa. |
| [1.7](https://developer.apple.com/app-store/review/guidelines/#1.7) | NOT APPLICABLE | — | Không phải dịch vụ báo tội phạm. |

### 2. Hiệu năng và tính hoàn chỉnh

| Mục | Trạng thái | Đối chiếu | Cơ sở |
| --- | --- | --- | --- |
| [2.1](https://developer.apple.com/app-store/review/guidelines/#2.1) | UNVERIFIED | OPS01, META01 | Cần tài khoản duyệt, máy thật và toàn bộ hành trình, gồm trạng thái mạng xấu. |
| [2.1(a)](https://developer.apple.com/app-store/review/guidelines/#2.1) | UNVERIFIED | OPS01, META01 | Cần tài khoản duyệt, máy thật và toàn bộ hành trình, gồm trạng thái mạng xấu. |
| [2.1(b)](https://developer.apple.com/app-store/review/guidelines/#2.1) | UNVERIFIED | IAP01, IAP04, IAP05 | Từng bị từ chối. Chưa có giao dịch từ bản thay thế. |
| [2.2](https://developer.apple.com/app-store/review/guidelines/#2.2) | UNVERIFIED | OPS01 | Chưa xem gói Store cuối và cơ chế phân phối beta thực. |
| [2.3](https://developer.apple.com/app-store/review/guidelines/#2.3) | UNVERIFIED | META01, OPS01 | Đối chiếu tính năng, ghi chú thay đổi, tính trung thực và lịch sử xét duyệt. |
| [2.3.1](https://developer.apple.com/app-store/review/guidelines/#2.3.1) | UNVERIFIED | META01, OPS01 | Đối chiếu tính năng, ghi chú thay đổi, tính trung thực và lịch sử xét duyệt. |
| [2.3.1(a)](https://developer.apple.com/app-store/review/guidelines/#2.3.1) | UNVERIFIED | META01, OPS01 | Đối chiếu tính năng, ghi chú thay đổi, tính trung thực và lịch sử xét duyệt. |
| [2.3.1(b)](https://developer.apple.com/app-store/review/guidelines/#2.3.1) | UNVERIFIED | META01, OPS01 | Đối chiếu tính năng, ghi chú thay đổi, tính trung thực và lịch sử xét duyệt. |
| [2.3.2](https://developer.apple.com/app-store/review/guidelines/#2.3.2) | UNVERIFIED | IAP03 | Kiểm tra giới hạn gói, chi phí và nội dung quảng bá IAP. |
| [2.3.3](https://developer.apple.com/app-store/review/guidelines/#2.3.3) | UNVERIFIED | META01 | Thiếu ảnh, preview và danh mục thực tế. |
| [2.3.4](https://developer.apple.com/app-store/review/guidelines/#2.3.4) | UNVERIFIED | META01 | Thiếu ảnh, preview và danh mục thực tế. |
| [2.3.5](https://developer.apple.com/app-store/review/guidelines/#2.3.5) | UNVERIFIED | META01 | Thiếu ảnh, preview và danh mục thực tế. |
| [2.3.6](https://developer.apple.com/app-store/review/guidelines/#2.3.6) | UNVERIFIED | PR05 | Thiếu bảng hỏi độ tuổi. |
| [2.3.7](https://developer.apple.com/app-store/review/guidelines/#2.3.7) | UNVERIFIED | META01 | Chưa đối chiếu tên, từ khóa, biểu tượng, mức phù hợp và ảnh có nhãn nền tảng khác. |
| [2.3.8](https://developer.apple.com/app-store/review/guidelines/#2.3.8) | UNVERIFIED | META01 | Chưa đối chiếu tên, từ khóa, biểu tượng, mức phù hợp và ảnh có nhãn nền tảng khác. |
| [2.3.9](https://developer.apple.com/app-store/review/guidelines/#2.3.9) | RISK | IP01 | Cần giấy phép cho mọi tài sản hiển thị. |
| [2.3.10](https://developer.apple.com/app-store/review/guidelines/#2.3.10) | UNVERIFIED | META01 | Chưa đối chiếu tên, từ khóa, biểu tượng, mức phù hợp và ảnh có nhãn nền tảng khác. |
| [2.3.11](https://developer.apple.com/app-store/review/guidelines/#2.3.11) | UNVERIFIED | META01 | Kiểm tra nếu dùng đặt trước, ghi chú phiên bản, sự kiện và tài sản sáng tạo trên Store. |
| [2.3.12](https://developer.apple.com/app-store/review/guidelines/#2.3.12) | UNVERIFIED | META01 | Kiểm tra nếu dùng đặt trước, ghi chú phiên bản, sự kiện và tài sản sáng tạo trên Store. |
| [2.3.13](https://developer.apple.com/app-store/review/guidelines/#2.3.13) | UNVERIFIED | META01 | Kiểm tra nếu dùng đặt trước, ghi chú phiên bản, sự kiện và tài sản sáng tạo trên Store. |
| [2.3.14](https://developer.apple.com/app-store/review/guidelines/#2.3.14) | UNVERIFIED | META01 | Kiểm tra nếu dùng đặt trước, ghi chú phiên bản, sự kiện và tài sản sáng tạo trên Store. |
| [2.4](https://developer.apple.com/app-store/review/guidelines/#2.4) | UNVERIFIED | UX01, OPS01 | Kiểm tra iPhone, iPad, tài nguyên, nhiệt, pin và sử dụng micro khi chuyển nền. |
| [2.4.1](https://developer.apple.com/app-store/review/guidelines/#2.4.1) | UNVERIFIED | UX01, OPS01 | Kiểm tra iPhone, iPad, tài nguyên, nhiệt, pin và sử dụng micro khi chuyển nền. |
| [2.4.2](https://developer.apple.com/app-store/review/guidelines/#2.4.2) | UNVERIFIED | UX01, OPS01 | Kiểm tra iPhone, iPad, tài nguyên, nhiệt, pin và sử dụng micro khi chuyển nền. |
| [2.4.3](https://developer.apple.com/app-store/review/guidelines/#2.4.3) | NOT APPLICABLE | — | Không có bản tvOS trong phạm vi. |
| [2.4.4](https://developer.apple.com/app-store/review/guidelines/#2.4.4) | UNVERIFIED | IOS03 | Kiểm tra trải nghiệm từ chối quyền, không buộc sửa thiết lập không liên quan. |
| [2.4.5](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(i)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(ii)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(iii)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(iv)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(v)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(vi)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(vii)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(viii)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.4.5(ix)](https://developer.apple.com/app-store/review/guidelines/#2.4.5) | NOT APPLICABLE | — | Các điều kiện riêng của Mac App Store. Đối tượng là Runner iOS. |
| [2.5](https://developer.apple.com/app-store/review/guidelines/#2.5) | UNVERIFIED | IOS01, OPS01 | Cần kiểm API công khai, code thực thi tải sau, container và thư viện trong archive đã ký. |
| [2.5.1](https://developer.apple.com/app-store/review/guidelines/#2.5.1) | UNVERIFIED | IOS01, OPS01 | Cần kiểm API công khai, code thực thi tải sau, container và thư viện trong archive đã ký. |
| [2.5.2](https://developer.apple.com/app-store/review/guidelines/#2.5.2) | UNVERIFIED | IOS01, OPS01 | Cần kiểm API công khai, code thực thi tải sau, container và thư viện trong archive đã ký. |
| [2.5.3](https://developer.apple.com/app-store/review/guidelines/#2.5.3) | UNVERIFIED | IOS01, OPS01 | Cần kiểm API công khai, code thực thi tải sau, container và thư viện trong archive đã ký. |
| [2.5.4](https://developer.apple.com/app-store/review/guidelines/#2.5.4) | RISK | IOS02, PR04 | Dùng fetch và remote notification. Kiểm tra mục đích cùng nội dung. |
| [2.5.5](https://developer.apple.com/app-store/review/guidelines/#2.5.5) | UNVERIFIED | OPS01 | Chưa thử IPv6-only, DNS64 và cách mở web trong app trên máy. |
| [2.5.6](https://developer.apple.com/app-store/review/guidelines/#2.5.6) | UNVERIFIED | OPS01 | Chưa thử IPv6-only, DNS64 và cách mở web trong app trên máy. |
| [2.5.7](https://developer.apple.com/app-store/review/guidelines/#2.5.7) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [2.5.8](https://developer.apple.com/app-store/review/guidelines/#2.5.8) | NOT APPLICABLE | — | Không có launcher hoặc desktop thay thế. |
| [2.5.9](https://developer.apple.com/app-store/review/guidelines/#2.5.9) | UNVERIFIED | IOS03 | Kiểm tra nút phần cứng, âm thanh và các tương tác hệ thống. |
| [2.5.10](https://developer.apple.com/app-store/review/guidelines/#2.5.10) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [2.5.11](https://developer.apple.com/app-store/review/guidelines/#2.5.11) | NOT APPLICABLE | — | Không tích hợp SiriKit, CallKit chặn cuộc gọi hay xác thực khuôn mặt tùy biến. |
| [2.5.11(i)](https://developer.apple.com/app-store/review/guidelines/#2.5.11) | NOT APPLICABLE | — | Không tích hợp SiriKit, CallKit chặn cuộc gọi hay xác thực khuôn mặt tùy biến. |
| [2.5.11(ii)](https://developer.apple.com/app-store/review/guidelines/#2.5.11) | NOT APPLICABLE | — | Không tích hợp SiriKit, CallKit chặn cuộc gọi hay xác thực khuôn mặt tùy biến. |
| [2.5.11(iii)](https://developer.apple.com/app-store/review/guidelines/#2.5.11) | NOT APPLICABLE | — | Không tích hợp SiriKit, CallKit chặn cuộc gọi hay xác thực khuôn mặt tùy biến. |
| [2.5.12](https://developer.apple.com/app-store/review/guidelines/#2.5.12) | NOT APPLICABLE | — | Không tích hợp SiriKit, CallKit chặn cuộc gọi hay xác thực khuôn mặt tùy biến. |
| [2.5.13](https://developer.apple.com/app-store/review/guidelines/#2.5.13) | NOT APPLICABLE | — | Không tích hợp SiriKit, CallKit chặn cuộc gọi hay xác thực khuôn mặt tùy biến. |
| [2.5.14](https://developer.apple.com/app-store/review/guidelines/#2.5.14) | RISK | IOS03 | Có quyền thu âm. Cần xác nhận chỉ báo và sự đồng ý trong từng màn. |
| [2.5.15](https://developer.apple.com/app-store/review/guidelines/#2.5.15) | UNVERIFIED | IOS03 | Cần thử trình chọn tài liệu Files và iCloud. |
| [2.5.16](https://developer.apple.com/app-store/review/guidelines/#2.5.16) | RISK | IOS02, PR04 | Dùng fetch và remote notification. Kiểm tra mục đích cùng nội dung. |
| [2.5.16(a)](https://developer.apple.com/app-store/review/guidelines/#2.5.16) | NOT APPLICABLE | — | Không thấy App Clip, Matter hoặc chức năng quảng cáo hiển thị. |
| [2.5.17](https://developer.apple.com/app-store/review/guidelines/#2.5.17) | NOT APPLICABLE | — | Không thấy App Clip, Matter hoặc chức năng quảng cáo hiển thị. |
| [2.5.18](https://developer.apple.com/app-store/review/guidelines/#2.5.18) | NOT APPLICABLE | — | Không thấy App Clip, Matter hoặc chức năng quảng cáo hiển thị. |
| [2.5.19](https://developer.apple.com/app-store/review/guidelines/#2.5.19) | UNVERIFIED | OPS01 | Kiểm tra cờ môi trường, quyền truy cập và ghi chú bản nộp. Mã Google vẫn cần cho Android. |

### 3. Kinh doanh

| Mục | Trạng thái | Đối chiếu | Cơ sở |
| --- | --- | --- | --- |
| [3.1](https://developer.apple.com/app-store/review/guidelines/#3.1) | UNVERIFIED | IAP01, IAP02, IAP05 | Nhánh iOS dùng IAP. Mua, hoàn tất và khôi phục thực chưa xác minh. |
| [3.1.1](https://developer.apple.com/app-store/review/guidelines/#3.1.1) | UNVERIFIED | IAP01, IAP02, IAP05 | Nhánh iOS dùng IAP. Mua, hoàn tất và khôi phục thực chưa xác minh. |
| [3.1.1(a)](https://developer.apple.com/app-store/review/guidelines/#3.1.1) | UNVERIFIED | META01 | Chưa xác minh liên kết mua trên bản phân phối và điều kiện từng storefront. Không thấy CTA VNPay trong luồng nâng cấp iOS. |
| [3.1.2](https://developer.apple.com/app-store/review/guidelines/#3.1.2) | UNVERIFIED | IAP02, IAP03, IAP04 | Đối chiếu giá trị liên tục, thời hạn, đổi cấp, giá và thông tin trước khi mua. |
| [3.1.2(a)](https://developer.apple.com/app-store/review/guidelines/#3.1.2) | UNVERIFIED | IAP02, IAP03, IAP04 | Đối chiếu giá trị liên tục, thời hạn, đổi cấp, giá và thông tin trước khi mua. |
| [3.1.2(b)](https://developer.apple.com/app-store/review/guidelines/#3.1.2) | UNVERIFIED | IAP02, IAP03, IAP04 | Đối chiếu giá trị liên tục, thời hạn, đổi cấp, giá và thông tin trước khi mua. |
| [3.1.2(c)](https://developer.apple.com/app-store/review/guidelines/#3.1.2) | UNVERIFIED | IAP02, IAP03, IAP04, DEL01 | Đối chiếu giá trị liên tục, thời hạn, đổi cấp, giá và thông tin trước khi mua. |
| [3.1.3](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | UNVERIFIED | IAP02 | Đối chiếu quyền từ web và các nền tảng khác với những gì bán qua IAP. |
| [3.1.3(a)](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | NOT APPLICABLE | — | Dịch vụ luyện tập cá nhân có thuê bao, không chỉ đọc nội dung, bán doanh nghiệp, vật lý, companion miễn phí hay quản lý quảng cáo. |
| [3.1.3(b)](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | UNVERIFIED | IAP02 | Đối chiếu quyền từ web và các nền tảng khác với những gì bán qua IAP. |
| [3.1.3(c)](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | NOT APPLICABLE | — | Dịch vụ luyện tập cá nhân có thuê bao, không chỉ đọc nội dung, bán doanh nghiệp, vật lý, companion miễn phí hay quản lý quảng cáo. |
| [3.1.3(d)](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | UNVERIFIED | IAP02 | Có lớp trực tuyến. Chưa chứng minh mô hình tính phí. Không suy rộng ngoại lệ một kèm một cho lớp nhóm hoặc gói số. |
| [3.1.3(e)](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | NOT APPLICABLE | — | Dịch vụ luyện tập cá nhân có thuê bao, không chỉ đọc nội dung, bán doanh nghiệp, vật lý, companion miễn phí hay quản lý quảng cáo. |
| [3.1.3(f)](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | NOT APPLICABLE | — | Dịch vụ luyện tập cá nhân có thuê bao, không chỉ đọc nội dung, bán doanh nghiệp, vật lý, companion miễn phí hay quản lý quảng cáo. |
| [3.1.3(g)](https://developer.apple.com/app-store/review/guidelines/#3.1.3) | NOT APPLICABLE | — | Dịch vụ luyện tập cá nhân có thuê bao, không chỉ đọc nội dung, bán doanh nghiệp, vật lý, companion miễn phí hay quản lý quảng cáo. |
| [3.1.4](https://developer.apple.com/app-store/review/guidelines/#3.1.4) | NOT APPLICABLE | — | Không mở khóa dựa phụ kiện và không có dịch vụ tiền mã hóa. |
| [3.1.5](https://developer.apple.com/app-store/review/guidelines/#3.1.5) | NOT APPLICABLE | — | Không mở khóa dựa phụ kiện và không có dịch vụ tiền mã hóa. |
| [3.1.5(i)](https://developer.apple.com/app-store/review/guidelines/#3.1.5) | NOT APPLICABLE | — | Không mở khóa dựa phụ kiện và không có dịch vụ tiền mã hóa. |
| [3.1.5(ii)](https://developer.apple.com/app-store/review/guidelines/#3.1.5) | NOT APPLICABLE | — | Không mở khóa dựa phụ kiện và không có dịch vụ tiền mã hóa. |
| [3.1.5(iii)](https://developer.apple.com/app-store/review/guidelines/#3.1.5) | NOT APPLICABLE | — | Không mở khóa dựa phụ kiện và không có dịch vụ tiền mã hóa. |
| [3.1.5(iv)](https://developer.apple.com/app-store/review/guidelines/#3.1.5) | NOT APPLICABLE | — | Không mở khóa dựa phụ kiện và không có dịch vụ tiền mã hóa. |
| [3.1.5(v)](https://developer.apple.com/app-store/review/guidelines/#3.1.5) | NOT APPLICABLE | — | Không mở khóa dựa phụ kiện và không có dịch vụ tiền mã hóa. |
| [3.2](https://developer.apple.com/app-store/review/guidelines/#3.2) | UNVERIFIED | META01 | Xác nhận điều kiện truy cập và giới hạn lãnh thổ thực tế. |
| [3.2.1](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(i)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(ii)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(iii)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(iv)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(v)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(vi)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(vii)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.1(viii)](https://developer.apple.com/app-store/review/guidelines/#3.2.1) | NOT APPLICABLE | — | Không kinh doanh danh mục app, cho thuê nội dung, Wallet, bảo hiểm, quyên góp, quà tiền hoặc giao dịch tài chính. |
| [3.2.2](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | UNVERIFIED | META01 | Xác nhận điều kiện truy cập và giới hạn lãnh thổ thực tế. |
| [3.2.2(i)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Không phân phối ứng dụng, tạo lưu lượng quảng cáo, huy động vốn, can thiệp hạng dịch vụ khác, giao dịch quyền chọn hoặc cho vay. |
| [3.2.2(ii)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [3.2.2(iii)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Không phân phối ứng dụng, tạo lưu lượng quảng cáo, huy động vốn, can thiệp hạng dịch vụ khác, giao dịch quyền chọn hoặc cho vay. |
| [3.2.2(iv)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Không phân phối ứng dụng, tạo lưu lượng quảng cáo, huy động vốn, can thiệp hạng dịch vụ khác, giao dịch quyền chọn hoặc cho vay. |
| [3.2.2(v)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | UNVERIFIED | META01 | Xác nhận điều kiện truy cập và giới hạn lãnh thổ thực tế. |
| [3.2.2(vi)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [3.2.2(vii)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Không phân phối ứng dụng, tạo lưu lượng quảng cáo, huy động vốn, can thiệp hạng dịch vụ khác, giao dịch quyền chọn hoặc cho vay. |
| [3.2.2(viii)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Không phân phối ứng dụng, tạo lưu lượng quảng cáo, huy động vốn, can thiệp hạng dịch vụ khác, giao dịch quyền chọn hoặc cho vay. |
| [3.2.2(ix)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | NOT APPLICABLE | — | Không phân phối ứng dụng, tạo lưu lượng quảng cáo, huy động vốn, can thiệp hạng dịch vụ khác, giao dịch quyền chọn hoặc cho vay. |
| [3.2.2(x)](https://developer.apple.com/app-store/review/guidelines/#3.2.2) | PASS | S06 | Không thấy khóa tính năng bằng đánh giá hoặc tải app trong mã Flutter đã rà. |

### 4. Thiết kế

| Mục | Trạng thái | Đối chiếu | Cơ sở |
| --- | --- | --- | --- |
| [4.1](https://developer.apple.com/app-store/review/guidelines/#4.1) | UNVERIFIED | META01, IP01 | Chưa so thương hiệu, icon, nội dung giả mạo và quyền dùng tên trên Store. |
| [4.1(a)](https://developer.apple.com/app-store/review/guidelines/#4.1) | UNVERIFIED | META01, IP01 | Chưa so thương hiệu, icon, nội dung giả mạo và quyền dùng tên trên Store. |
| [4.1(b)](https://developer.apple.com/app-store/review/guidelines/#4.1) | UNVERIFIED | META01, IP01 | Chưa so thương hiệu, icon, nội dung giả mạo và quyền dùng tên trên Store. |
| [4.1(c)](https://developer.apple.com/app-store/review/guidelines/#4.1) | UNVERIFIED | META01, IP01 | Chưa so thương hiệu, icon, nội dung giả mạo và quyền dùng tên trên Store. |
| [4.2](https://developer.apple.com/app-store/review/guidelines/#4.2) | UNVERIFIED | S05, OPS01 | Giá trị học tập có bằng chứng trong mã. Khả năng hoạt động độc lập trên máy đích còn chờ thử. |
| [4.2.1](https://developer.apple.com/app-store/review/guidelines/#4.2.1) | NOT APPLICABLE | — | Không có ARKit. |
| [4.2.2](https://developer.apple.com/app-store/review/guidelines/#4.2.2) | PASS | S05 | Ứng dụng có giá trị học tập tương tác riêng với thu âm, luyện tập và lịch sử. |
| [4.2.3](https://developer.apple.com/app-store/review/guidelines/#4.2.3) | UNVERIFIED | OPS01 | Thử phụ thuộc app khác khi tham gia buổi học và thông báo dung lượng tải mô hình dịch. |
| [4.2.3(i)](https://developer.apple.com/app-store/review/guidelines/#4.2.3) | UNVERIFIED | OPS01 | Thử phụ thuộc app khác khi tham gia buổi học và thông báo dung lượng tải mô hình dịch. |
| [4.2.3(ii)](https://developer.apple.com/app-store/review/guidelines/#4.2.3) | UNVERIFIED | OPS01 | Thử phụ thuộc app khác khi tham gia buổi học và thông báo dung lượng tải mô hình dịch. |
| [4.2.4](https://developer.apple.com/app-store/review/guidelines/#4.2.4) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [4.2.5](https://developer.apple.com/app-store/review/guidelines/#4.2.5) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [4.2.6](https://developer.apple.com/app-store/review/guidelines/#4.2.6) | UNVERIFIED | META01 | Chưa so các app cùng nhà phát hành, nguồn mẫu thương mại và trùng lặp danh mục. |
| [4.2.7](https://developer.apple.com/app-store/review/guidelines/#4.2.7) | NOT APPLICABLE | — | Không có máy tính từ xa hoặc streaming game. |
| [4.2.7(a)](https://developer.apple.com/app-store/review/guidelines/#4.2.7) | NOT APPLICABLE | — | Không có máy tính từ xa hoặc streaming game. |
| [4.2.7(b)](https://developer.apple.com/app-store/review/guidelines/#4.2.7) | NOT APPLICABLE | — | Không có máy tính từ xa hoặc streaming game. |
| [4.2.7(c)](https://developer.apple.com/app-store/review/guidelines/#4.2.7) | NOT APPLICABLE | — | Không có máy tính từ xa hoặc streaming game. |
| [4.2.7(d)](https://developer.apple.com/app-store/review/guidelines/#4.2.7) | NOT APPLICABLE | — | Không có máy tính từ xa hoặc streaming game. |
| [4.2.7(e)](https://developer.apple.com/app-store/review/guidelines/#4.2.7) | NOT APPLICABLE | — | Không có máy tính từ xa hoặc streaming game. |
| [4.3](https://developer.apple.com/app-store/review/guidelines/#4.3) | UNVERIFIED | META01 | Chưa so các app cùng nhà phát hành, nguồn mẫu thương mại và trùng lặp danh mục. |
| [4.3(a)](https://developer.apple.com/app-store/review/guidelines/#4.3) | UNVERIFIED | META01 | Chưa so các app cùng nhà phát hành, nguồn mẫu thương mại và trùng lặp danh mục. |
| [4.3(b)](https://developer.apple.com/app-store/review/guidelines/#4.3) | UNVERIFIED | META01 | Chưa so các app cùng nhà phát hành, nguồn mẫu thương mại và trùng lặp danh mục. |
| [4.4](https://developer.apple.com/app-store/review/guidelines/#4.4) | NOT APPLICABLE | — | Không thấy target bàn phím, Safari hoặc extension phân phối độc lập. |
| [4.4.1](https://developer.apple.com/app-store/review/guidelines/#4.4.1) | NOT APPLICABLE | — | Không thấy target bàn phím, Safari hoặc extension phân phối độc lập. |
| [4.4.2](https://developer.apple.com/app-store/review/guidelines/#4.4.2) | NOT APPLICABLE | — | Không thấy target bàn phím, Safari hoặc extension phân phối độc lập. |
| [4.4.3](https://developer.apple.com/app-store/review/guidelines/#4.4.3) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [4.5](https://developer.apple.com/app-store/review/guidelines/#4.5) | UNVERIFIED | OPS01, PR04 | Cần kiểm tra dịch vụ Apple, nguồn thông tin và vận hành chống spam. |
| [4.5.1](https://developer.apple.com/app-store/review/guidelines/#4.5.1) | UNVERIFIED | OPS01, PR04 | Cần kiểm tra dịch vụ Apple, nguồn thông tin và vận hành chống spam. |
| [4.5.2](https://developer.apple.com/app-store/review/guidelines/#4.5.2) | NOT APPLICABLE | — | Không dùng Apple Music hay Game Center. Xếp hạng học tập do ứng dụng quản lý. |
| [4.5.2(i)](https://developer.apple.com/app-store/review/guidelines/#4.5.2) | NOT APPLICABLE | — | Không dùng Apple Music hay Game Center. Xếp hạng học tập do ứng dụng quản lý. |
| [4.5.2(ii)](https://developer.apple.com/app-store/review/guidelines/#4.5.2) | NOT APPLICABLE | — | Không dùng Apple Music hay Game Center. Xếp hạng học tập do ứng dụng quản lý. |
| [4.5.2(iii)](https://developer.apple.com/app-store/review/guidelines/#4.5.2) | NOT APPLICABLE | — | Không dùng Apple Music hay Game Center. Xếp hạng học tập do ứng dụng quản lý. |
| [4.5.3](https://developer.apple.com/app-store/review/guidelines/#4.5.3) | UNVERIFIED | OPS01, PR04 | Cần kiểm tra dịch vụ Apple, nguồn thông tin và vận hành chống spam. |
| [4.5.4](https://developer.apple.com/app-store/review/guidelines/#4.5.4) | RISK | PR04 | Có thể lộ trích đoạn chat trên màn hình khóa. |
| [4.5.5](https://developer.apple.com/app-store/review/guidelines/#4.5.5) | NOT APPLICABLE | — | Không dùng Apple Music hay Game Center. Xếp hạng học tập do ứng dụng quản lý. |
| [4.5.6](https://developer.apple.com/app-store/review/guidelines/#4.5.6) | UNVERIFIED | META01 | Kiểm tra emoji trong tài sản đóng gói và metadata. |
| [4.6](https://developer.apple.com/app-store/review/guidelines/#4.6) | NOT APPLICABLE | — | Apple bỏ trống số này trong bản đối chiếu. |
| [4.7](https://developer.apple.com/app-store/review/guidelines/#4.7) | UNVERIFIED | AI02 | Tutor là hội thoại tích hợp. Cần phân định với phần mềm chatbot được cung cấp từ xa. Nếu áp dụng, rà cầu nối API, quyền, chỉ mục, universal link và hạn tuổi. |
| [4.7.1](https://developer.apple.com/app-store/review/guidelines/#4.7.1) | RISK | AI02, UG01 | Nếu thuộc 4.7, còn rủi ro về bảo vệ dữ liệu, kiểm duyệt và thanh toán. |
| [4.7.2](https://developer.apple.com/app-store/review/guidelines/#4.7.2) | UNVERIFIED | AI02 | Tutor là hội thoại tích hợp. Cần phân định với phần mềm chatbot được cung cấp từ xa. Nếu áp dụng, rà cầu nối API, quyền, chỉ mục, universal link và hạn tuổi. |
| [4.7.3](https://developer.apple.com/app-store/review/guidelines/#4.7.3) | UNVERIFIED | AI02 | Tutor là hội thoại tích hợp. Cần phân định với phần mềm chatbot được cung cấp từ xa. Nếu áp dụng, rà cầu nối API, quyền, chỉ mục, universal link và hạn tuổi. |
| [4.7.4](https://developer.apple.com/app-store/review/guidelines/#4.7.4) | UNVERIFIED | AI02 | Tutor là hội thoại tích hợp. Cần phân định với phần mềm chatbot được cung cấp từ xa. Nếu áp dụng, rà cầu nối API, quyền, chỉ mục, universal link và hạn tuổi. |
| [4.7.5](https://developer.apple.com/app-store/review/guidelines/#4.7.5) | UNVERIFIED | AI02 | Tutor là hội thoại tích hợp. Cần phân định với phần mềm chatbot được cung cấp từ xa. Nếu áp dụng, rà cầu nối API, quyền, chỉ mục, universal link và hạn tuổi. |
| [4.8](https://developer.apple.com/app-store/review/guidelines/#4.8) | PASS | S01 | Phạm vi mã iOS chỉ có đăng nhập tài khoản nội bộ, chặn cả OAuth callback. Bản nộp còn phải xác minh. |
| [4.9](https://developer.apple.com/app-store/review/guidelines/#4.9) | NOT APPLICABLE | — | Không triển khai Apple Pay. |
| [4.10](https://developer.apple.com/app-store/review/guidelines/#4.10) | PASS | S02 | Gói trong mã bán dịch vụ học tập và hạn mức, không bán riêng quyền hệ thống. |

### 5. Pháp lý

| Mục | Trạng thái | Đối chiếu | Cơ sở |
| --- | --- | --- | --- |
| [5.1](https://developer.apple.com/app-store/review/guidelines/#5.1) | FAIL | AI01 | Thiếu đồng ý rõ ràng trước chia sẻ dữ liệu cá nhân với AI. Các mục cha phản ánh cùng lỗi. |
| [5.1.1](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | RISK | PR01, PR02 | Chính sách có trong app nhưng cần khớp xử lý và xóa thực. |
| [5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | RISK | PR01, PR02, IOS01 | Chính sách có trong app nhưng cần khớp xử lý và xóa thực. |
| [5.1.1(ii)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | FAIL | AI01, SEC01, IOS03 | Quyền thu âm không bao phủ việc chia sẻ dữ liệu cá nhân cho AI. |
| [5.1.1(iii)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | RISK | PR03 | Giảm tên thật, lịch sử và thông tin trong dữ liệu đầu vào. |
| [5.1.1(iv)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | UNVERIFIED | IOS03 | Thử đúng hành vi khi quyền bị từ chối hoặc rút lại. |
| [5.1.1(v)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | RISK | PR02, DEL01 | Có xóa trong app, cần kiểm tra dữ liệu còn lại và thuê bao. |
| [5.1.1(vi)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | UNVERIFIED | IOS01 | Kiểm tra SDK thu thập ngầm và cách hiển thị web thực tế. |
| [5.1.1(vii)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | UNVERIFIED | IOS01 | Kiểm tra SDK thu thập ngầm và cách hiển thị web thực tế. |
| [5.1.1(viii)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | UNVERIFIED | PR03, PR05 | Rà dữ liệu do giáo viên cung cấp, tổ chức sở hữu app và trường hợp dữ liệu cá nhân nhạy cảm. |
| [5.1.1(ix)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | UNVERIFIED | PR03, PR05 | Rà dữ liệu do giáo viên cung cấp, tổ chức sở hữu app và trường hợp dữ liệu cá nhân nhạy cảm. |
| [5.1.1(x)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) | NOT APPLICABLE | — | Không dựa trên ngoại lệ lấy thông tin liên hệ tùy chọn. Tài khoản dùng để lưu dữ liệu học. |
| [5.1.2](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | FAIL | AI01 | Thiếu đồng ý rõ ràng trước chia sẻ dữ liệu cá nhân với AI. Các mục cha phản ánh cùng lỗi. |
| [5.1.2(i)](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | FAIL | AI01, PR01, PR03, PR04, IOS01 | Thiếu đồng ý rõ ràng trước chia sẻ dữ liệu cá nhân với AI. Các mục cha phản ánh cùng lỗi. |
| [5.1.2(ii)](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | UNVERIFIED | PR01, IOS01 | Chưa kiểm tra hợp đồng sử dụng lại dữ liệu, liên kết định danh và theo dõi. |
| [5.1.2(iii)](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | UNVERIFIED | PR01, IOS01 | Chưa kiểm tra hợp đồng sử dụng lại dữ liệu, liên kết định danh và theo dõi. |
| [5.1.2(iv)](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | UNVERIFIED | PR01 | Có chọn ảnh đại diện. Đối chiếu dữ liệu ảnh không dùng tạo danh bạ hoặc liên hệ trái phép. |
| [5.1.2(v)](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | UNVERIFIED | PR01 | Có chọn ảnh đại diện. Đối chiếu dữ liệu ảnh không dùng tạo danh bạ hoặc liên hệ trái phép. |
| [5.1.2(vi)](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | NOT APPLICABLE | — | Không thấy sử dụng HomeKit, HealthKit hoặc Apple Pay. |
| [5.1.2(vii)](https://developer.apple.com/app-store/review/guidelines/#5.1.2) | NOT APPLICABLE | — | Không thấy sử dụng HomeKit, HealthKit hoặc Apple Pay. |
| [5.1.3](https://developer.apple.com/app-store/review/guidelines/#5.1.3) | NOT APPLICABLE | — | Không dùng dữ liệu sức khỏe, nghiên cứu y tế hay HealthKit. |
| [5.1.3(i)](https://developer.apple.com/app-store/review/guidelines/#5.1.3) | NOT APPLICABLE | — | Không dùng dữ liệu sức khỏe, nghiên cứu y tế hay HealthKit. |
| [5.1.3(ii)](https://developer.apple.com/app-store/review/guidelines/#5.1.3) | NOT APPLICABLE | — | Không dùng dữ liệu sức khỏe, nghiên cứu y tế hay HealthKit. |
| [5.1.3(iii)](https://developer.apple.com/app-store/review/guidelines/#5.1.3) | NOT APPLICABLE | — | Không dùng dữ liệu sức khỏe, nghiên cứu y tế hay HealthKit. |
| [5.1.3(iv)](https://developer.apple.com/app-store/review/guidelines/#5.1.3) | NOT APPLICABLE | — | Không dùng dữ liệu sức khỏe, nghiên cứu y tế hay HealthKit. |
| [5.1.4](https://developer.apple.com/app-store/review/guidelines/#5.1.4) | UNVERIFIED | PR05 | Chưa rõ người dùng trẻ em, quyền cha mẹ và điều kiện SDK. |
| [5.1.4(a)](https://developer.apple.com/app-store/review/guidelines/#5.1.4) | UNVERIFIED | PR05 | Chưa rõ người dùng trẻ em, quyền cha mẹ và điều kiện SDK. |
| [5.1.4(b)](https://developer.apple.com/app-store/review/guidelines/#5.1.4) | UNVERIFIED | PR05 | Chưa rõ người dùng trẻ em, quyền cha mẹ và điều kiện SDK. |
| [5.1.5](https://developer.apple.com/app-store/review/guidelines/#5.1.5) | NOT APPLICABLE | — | Không thấy Core Location hoặc quyền vị trí cho luồng đã rà. |
| [5.2](https://developer.apple.com/app-store/review/guidelines/#5.2) | RISK | IP01, OPS02 | Điều kiện sử dụng lại và quyền thương mại cần đối chiếu. |
| [5.2.1](https://developer.apple.com/app-store/review/guidelines/#5.2.1) | RISK | IP01 | Điều kiện sử dụng lại và quyền thương mại cần đối chiếu. |
| [5.2.2](https://developer.apple.com/app-store/review/guidelines/#5.2.2) | RISK | IP01 | Điều kiện sử dụng lại và quyền thương mại cần đối chiếu. |
| [5.2.3](https://developer.apple.com/app-store/review/guidelines/#5.2.3) | UNVERIFIED | IP01, META01 | Kiểm quyền tải media bên ngoài và tài sản có sản phẩm Apple, tuyên bố bảo chứng, giải thưởng nếu có. |
| [5.2.4](https://developer.apple.com/app-store/review/guidelines/#5.2.4) | UNVERIFIED | IP01, META01 | Kiểm quyền tải media bên ngoài và tài sản có sản phẩm Apple, tuyên bố bảo chứng, giải thưởng nếu có. |
| [5.2.4(a)](https://developer.apple.com/app-store/review/guidelines/#5.2.4) | UNVERIFIED | IP01, META01 | Kiểm quyền tải media bên ngoài và tài sản có sản phẩm Apple, tuyên bố bảo chứng, giải thưởng nếu có. |
| [5.2.4(b)](https://developer.apple.com/app-store/review/guidelines/#5.2.4) | UNVERIFIED | IP01, META01 | Kiểm quyền tải media bên ngoài và tài sản có sản phẩm Apple, tuyên bố bảo chứng, giải thưởng nếu có. |
| [5.2.5](https://developer.apple.com/app-store/review/guidelines/#5.2.5) | UNVERIFIED | IP01, META01 | Kiểm quyền tải media bên ngoài và tài sản có sản phẩm Apple, tuyên bố bảo chứng, giải thưởng nếu có. |
| [5.3](https://developer.apple.com/app-store/review/guidelines/#5.3) | NOT APPLICABLE | — | Không có cờ bạc, xổ số, cuộc thi nhận thưởng, VPN hoặc MDM. Điểm học không quy đổi tiền trong luồng đã rà. |
| [5.3.1](https://developer.apple.com/app-store/review/guidelines/#5.3.1) | NOT APPLICABLE | — | Không có cờ bạc, xổ số, cuộc thi nhận thưởng, VPN hoặc MDM. Điểm học không quy đổi tiền trong luồng đã rà. |
| [5.3.2](https://developer.apple.com/app-store/review/guidelines/#5.3.2) | NOT APPLICABLE | — | Không có cờ bạc, xổ số, cuộc thi nhận thưởng, VPN hoặc MDM. Điểm học không quy đổi tiền trong luồng đã rà. |
| [5.3.3](https://developer.apple.com/app-store/review/guidelines/#5.3.3) | NOT APPLICABLE | — | Không có cờ bạc, xổ số, cuộc thi nhận thưởng, VPN hoặc MDM. Điểm học không quy đổi tiền trong luồng đã rà. |
| [5.3.4](https://developer.apple.com/app-store/review/guidelines/#5.3.4) | NOT APPLICABLE | — | Không có cờ bạc, xổ số, cuộc thi nhận thưởng, VPN hoặc MDM. Điểm học không quy đổi tiền trong luồng đã rà. |
| [5.4](https://developer.apple.com/app-store/review/guidelines/#5.4) | NOT APPLICABLE | — | Không có cờ bạc, xổ số, cuộc thi nhận thưởng, VPN hoặc MDM. Điểm học không quy đổi tiền trong luồng đã rà. |
| [5.5](https://developer.apple.com/app-store/review/guidelines/#5.5) | NOT APPLICABLE | — | Không có cờ bạc, xổ số, cuộc thi nhận thưởng, VPN hoặc MDM. Điểm học không quy đổi tiền trong luồng đã rà. |
| [5.6](https://developer.apple.com/app-store/review/guidelines/#5.6) | UNVERIFIED | META01, UX01 | Hành vi nhà phát triển, đánh giá, định danh, quảng bá, chất lượng vận hành cần Connect và chỉ số thực. |
| [5.6.1](https://developer.apple.com/app-store/review/guidelines/#5.6.1) | UNVERIFIED | META01, UX01 | Hành vi nhà phát triển, đánh giá, định danh, quảng bá, chất lượng vận hành cần Connect và chỉ số thực. |
| [5.6.2](https://developer.apple.com/app-store/review/guidelines/#5.6.2) | UNVERIFIED | META01, UX01, OPS02 | Hành vi nhà phát triển, đánh giá, định danh, quảng bá, chất lượng vận hành cần Connect và chỉ số thực. |
| [5.6.3](https://developer.apple.com/app-store/review/guidelines/#5.6.3) | UNVERIFIED | META01, UX01 | Hành vi nhà phát triển, đánh giá, định danh, quảng bá, chất lượng vận hành cần Connect và chỉ số thực. |
| [5.6.4](https://developer.apple.com/app-store/review/guidelines/#5.6.4) | UNVERIFIED | META01, UX01 | Hành vi nhà phát triển, đánh giá, định danh, quảng bá, chất lượng vận hành cần Connect và chỉ số thực. |

## 8. Kiểm tra trước khi gửi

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

### Thứ tự sửa và điều kiện mở lại

1. **Dừng gửi** cho tới khi hoàn tất AI01 và UG01. Cần cả bản iOS, Backend, công cụ quản trị và quy trình vận hành. Quyền đồng ý phải được kiểm tra cả trên máy chủ.
2. **Trước khi đóng gói** xử lý các mục P1, chốt quyền ARASAAC, chính sách, độ tuổi, xóa dữ liệu, phạm vi test entitlement và quyền nghiệp vụ qua nhiều thiết bị. Kiểm tra schema và migration áp dụng theo quy trình phát hành, giữ nguyên bí mật hiện hữu. Không tự bật Sandbox đại trà hoặc chuyển chủ.
3. **Trước khi chọn build** hoàn tất kiểm thử thiết bị và giao dịch trên đúng archive. Kiểm tra P2, ghi nhận bằng chứng và phân công P3. Đảm bảo quyền truy cập, metadata, sản phẩm và mô tả hai ngôn ngữ. Đối chiếu lại các mục còn UNVERIFIED với người chịu trách nhiệm.
4. **Quyết định** chỉ xét GO sau khi không còn P0, mọi P1 đã có bằng chứng xử lý hoặc xác nhận không áp dụng và không còn điểm bắt buộc chưa kiểm chứng. Không có xác suất duyệt dự đoán. Xem [checklist](APP_STORE_REVIEW_CHECKLIST.md) và [dữ liệu có cấu trúc](APP_STORE_REVIEW_FINDINGS.json).

## Phụ lục A · Điều hướng

Đã liệt kê 91 khai báo GoRoute qua 6 tệp. Mỗi dòng là một biểu thức path, có thể sinh nhiều URL và có thể là tuyến con hoặc chuyển hướng. Cột cuối là tên tìm thấy gần builder hoặc loại điều hướng. Không suy ra số màn độc lập hay tỷ lệ đã chạy. Mỗi hàng có trạng thái runtime **UNVERIFIED**. Với từng tuyến, thử vào đúng vai trò và sai vai trò, ID thiếu hoặc sai, nội dung trống, offline, retry, tải chậm, back và đổi tài khoản. Mở thêm dialog, sheet, tab và CTA trong từng màn.

### `lib/app/router/app_router.dart`

| Dòng | Biểu thức đường dẫn | Đích hoặc nhánh gần nhất |
| --- | --- | --- |
| 173 | `AppRoutes.league` | LeaguePage |
| 186 | `AppRoutes.profileInformation` | PersonalInformationPage |
| 191 | `AppRoutes.homePersonalization` | HomePersonalizationPage |
| 195 | `'/learning/speaking'` | redirect |
| 200 | `'/settings'` | redirect |
| 205 | `'/settings/change-password'` | redirect |
| 210 | `AppRoutes.splash` | SplashPage |
| 214 | `AppRoutes.appIntro` | AppOnboardingPage |
| 242 | `AppRoutes.onboarding` | AccountSetupPage |
| 291 | `AppRoutes.login` | _authTransitionPage |
| 302 | `AppRoutes.register` | _authTransitionPage,RegisterPage |
| 328 | `AppRoutes.forgotPassword` | _authTransitionPage,ForgotPasswordPage |
| 358 | `AppRoutes.premium` | PremiumPage |
| 363 | `finalAssessmentPath` | FinalAssessmentPage |
| 371 | `'session'` | FinalAssessmentSessionPage |
| 379 | `'report/:id'` | FinalAssessmentReportPage |
| 416 | `AppRoutes.home` | HomePage |
| 431 | `AppRoutes.notifications` | NotificationPage |
| 440 | `AppRoutes.todayPlan` | TodayPlanPage |
| 460 | `AppRoutes.roadmap` | RoadmapPage |
| 477 | `'history'` | RoadmapHistoryPage |
| 483 | `':version'` | NotFoundPage,RoadmapHistoryPage |
| 509 | `AppRoutes.practice` | PracticePage |
| 514 | `'speaking'` | builder |
| 538 | `'scenarios'` | redirect |
| 545 | `'new'` | ScenarioEditorPage |
| 555 | `':id'` | CustomScenarioDetailPage |
| 568 | `'edit'` | ScenarioEditorPage |
| 588 | `'history'` | SpeakingHistoryPage |
| 595 | `':sessionId'` | SpeakingReportPage |
| 610 | `'reports/:sessionId'` | SpeakingReportPage |
| 627 | `AppRoutes.learning` | VocabularyHomePage |
| 650 | `AppRoutes.progress` | builder |
| 659 | `view.name` | builder |
| 668 | `'vocabulary'` | VocabularyProgressPage |
| 675 | `'history'` | RoundHistoryPage |
| 683 | `'pronunciation'` | IpaMasteryScreen |
| 694 | `AppRoutes.profile` | ProfilePage |
| 718 | `'settings'` | SettingsPage |
| 725 | `'appearance'` | SettingsPreferencePage |
| 732 | `'language'` | SettingsPreferencePage |
| 739 | `'change-password'` | ChangePasswordPage |
| 959 | `'pronunciation'` | PronunciationHomeScreen |
| 963 | `'assignment/:exampleWordId'` | NotFoundPage,IpaPracticeScreen |
| 989 | `'ipa'` | IpaLibraryScreen |
| 993 | `':phonemeId'` | IpaDetailScreen |
| 1007 | `'history'` | IpaHistoryScreen |
| 1017 | `':practiceId'` | IpaHistoryDetailScreen |
| 1032 | `'examples/:exampleWordId/practice'` | IpaPracticeScreen |
| 1052 | `'rules'` | PronunciationRulesScreen |
| 1056 | `':ruleId'` | PronunciationRuleDetailScreen |
| 1065 | `'minimal-pairs'` | MinimalPairsScreen |
| 1071 | `'mastery'` | IpaMasteryScreen |
| 1075 | `'bookmarks'` | IpaBookmarksScreen |
| 1079 | `'dialogues'` | _UnsupportedPronunciationRoutePage |
| 1083 | `':dialogueId'` | _UnsupportedPronunciationRoutePage |
| 1088 | `'turns/:turnId/practice'` | _UnsupportedPronunciationRoutePage |
| 1097 | `'history'` | _UnsupportedPronunciationRoutePage |

### `lib/app/router/chat_routes.dart`

| Dòng | Biểu thức đường dẫn | Đích hoặc nhánh gần nhất |
| --- | --- | --- |
| 12 | `chatListPath` | ChatConversationsPage |
| 24 | `'$chatListPath/course/:courseId/teacher'` | NotFoundPage |
| 48 | `'$chatListPath/teacher/:counterpartId'` | NotFoundPage,ChatContactPage |
| 64 | `'$chatListPath/:conversationId'` | NotFoundPage,ChatDetailPage |

### `lib/app/router/classroom_routes.dart`

| Dòng | Biểu thức đường dẫn | Đích hoặc nhánh gần nhất |
| --- | --- | --- |
| 19 | `'${ClassroomLocations.classes}/catalog/:courseId'` | ClassroomsPage |
| 39 | `ClassroomLocations.classes` | ClassroomsPage |
| 52 | `'${ClassroomLocations.classes}/:courseId'` | NotFoundPage,ClassroomDetailPage |

### `lib/app/router/tutor_routes.dart`

| Dòng | Biểu thức đường dẫn | Đích hoặc nhánh gần nhất |
| --- | --- | --- |
| 11 | `TutorLocations.root` | builder |
| 20 | `'${TutorLocations.root}/new'` | NotFoundPage |
| 55 | `'${TutorLocations.root}/:id'` | NotFoundPage |

### `lib/features/skill_practice/presentation/exercise_routes.dart`

| Dòng | Biểu thức đường dẫn | Đích hoặc nhánh gần nhất |
| --- | --- | --- |
| 25 | `'${ExerciseLocations.root}/start/:id'` | NotFoundPage,ExercisePageView |
| 87 | `'${ExerciseLocations.root}/results/:id'` | NotFoundPage,ExerciseResultPage |
| 102 | `ExerciseLocations.catalog(skill)` | ExerciseCatalogPage |
| 114 | `ExerciseLocations.history(skill)` | ExerciseCatalogPage |

### `lib/features/vocabulary/presentation/vocabulary_routes.dart`

| Dòng | Biểu thức đường dẫn | Đích hoặc nhánh gần nhất |
| --- | --- | --- |
| 51 | `'vocabulary/topics'` | VocabularyTopicsPage |
| 57 | `':id'` | NotFoundPage,VocabularyListPage |
| 74 | `'vocabulary/words'` | VocabularyListPage |
| 83 | `':id'` | NotFoundPage,VocabularyDetailPage |
| 101 | `'vocabulary/progress'` | redirect |
| 106 | `'vocabulary/game-history'` | redirect |
| 111 | `'vocabulary/flashcards'` | FlashcardPage |
| 127 | `'vocabulary/review'` | ReviewSessionPage |
| 149 | `'vocabulary/games'` | RoundCatalogPage |
| 169 | `'topic/:topicId'` | NotFoundPage,RoundWordsPage |
| 183 | `'history'` | NotFoundPage,RoundTopicHistoryPage |
| 199 | `'word/:wordId'` | NotFoundPage,WordRoundPage |
| 217 | `'round/:roundId'` | NotFoundPage,WordRoundPage |
| 239 | `'history'` | RoundHistoryPage |
| 253 | `':type'` | NotFoundPage |
| 280 | `'assignments'` | WordAssignmentsPage |
| 284 | `state.uri.path.replaceFirst(` | WordAssignmentsPage |
| 299 | `':courseId/:assignmentId'` | NotFoundPage,AssignmentEntryPage |
| 318 | `'submission'` | NotFoundPage,WordSubmissionPage |

## Phụ lục B · SDK và quyền riêng tư

Kiểm tra thư mục ios và darwin của 21 gói trong cache theo package_config và pubspec.lock, loại plugin web. Cột số là số tệp PrivacyInfo.xcprivacy trong mã plugin, không chứng minh có hoặc thiếu trong IPA. Mã lý do đọc từ NSPrivacyAccessedAPITypes, dấu gạch là không trích được lý do. Kiểm tra riêng Flutter engine, Firebase native, ML Kit, các Pod và Swift packages bắc cầu. Tình trạng archive của tất cả các hàng là **UNVERIFIED**.

| Gói cục bộ | Dòng pubspec.lock | Số tệp | Mã lý do |
| --- | --- | --- | --- |
| audio_session-0.1.25 | 68 | 0 | — |
| connectivity_plus-7.3.2 | 244 | 1 | — |
| file_selector_ios-0.5.3+6 | 396 | 1 | — |
| firebase_core-4.15.0 | 444 | 0 | — |
| firebase_crashlytics-5.4.0 | 468 | 0 | — |
| firebase_messaging-16.7.0 | 484 | 1 | CA92.1 |
| flutter_native_splash-2.4.8 | 582 | 0 | — |
| flutter_secure_storage_darwin-0.3.2 | 606 | 1 | — |
| google_mlkit_commons-0.13.0 | 728 | 0 | — |
| google_mlkit_translation-0.15.1 | 736 | 0 | — |
| image_picker_ios-0.8.13+10 | 832 | 1 | — |
| in_app_purchase_storekit-0.4.13+3 | 896 | 1 | — |
| just_audio-0.9.46 | 968 | 0 | — |
| open_file_ios-1.1.0 | 1144 | 0 | — |
| package_info_plus-10.2.2 | 1200 | 1 | — |
| permission_handler_apple-9.4.10 | 1296 | 1 | 1C8F.1 |
| record_ios-2.1.1 | 1432 | 1 | — |
| rive_native-0.1.11 | 1512 | 0 | — |
| shared_preferences_foundation-2.5.6 | 1544 | 1 | 1C8F.1 |
| sqflite_darwin-2.4.4 | 1685 | 1 | — |
| url_launcher_ios-6.4.2 | 1805 | 1 | — |

Đối chiếu cả nhóm API thời điểm tệp, thời gian khởi động, dung lượng đĩa, bàn phím đang bật và UserDefaults theo tài liệu hiện hành. Không sao chép các mã của plugin sang app. Xác định nơi thực sự gọi, mục đích, bên chịu trách nhiệm khai báo và lý do được phép cho từng nhóm.

## Phụ lục C · Nguồn

- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Yêu cầu nộp và SDK](https://developer.apple.com/news/upcoming-requirements/)
- [Metadata từng phiên bản](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)
- [Thuê bao tự gia hạn](https://developer.apple.com/app-store/subscriptions/)
- [StoreKit](https://developer.apple.com/documentation/storekit/)
- [Privacy manifests](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files)
- [API cần lý do](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [Yêu cầu SDK bên thứ ba](https://developer.apple.com/support/third-party-SDK-requirements/)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [App Privacy](https://developer.apple.com/app-store/app-privacy-details/)
- [Xóa tài khoản](https://developer.apple.com/support/offering-account-deletion-in-your-app/)
- [Tuân thủ xuất khẩu](https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance/)
- [Khai báo độ tuổi](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/)
- [Điều kiện sử dụng ARASAAC](https://arasaac.org/terms-of-use) và [EULA tiêu chuẩn](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/).

### Tra cứu đường dẫn theo tên tệp

| Tên rút gọn | Đường dẫn từ gốc kho |
| --- | --- |
| B/MySpeakingScenarioController.java | `src/main/java/com/example/english_app/controller/speaking/MySpeakingScenarioController.java` |
| B/TutorController.java | `src/main/java/com/example/english_app/controller/tutor/TutorController.java` |
| B/StoreSubscription.java | `src/main/java/com/example/english_app/entity/subscription/StoreSubscription.java` |
| B/UserSubscriptionRepository.java | `src/main/java/com/example/english_app/repository/subscription/UserSubscriptionRepository.java` |
| B/AccountDeletionScheduler.java | `src/main/java/com/example/english_app/scheduler/AccountDeletionScheduler.java` |
| B/SecurityConfig.java | `src/main/java/com/example/english_app/security/config/SecurityConfig.java` |
| B/CustomOAuth2UserService.java | `src/main/java/com/example/english_app/security/oauth2/CustomOAuth2UserService.java` |
| B/FinalFeedbackPromptBuilder.java | `src/main/java/com/example/english_app/service/assessment/FinalFeedbackPromptBuilder.java` |
| B/FinalFeedbackService.java | `src/main/java/com/example/english_app/service/assessment/FinalFeedbackService.java` |
| B/AzureAudioAnalysisService.java | `src/main/java/com/example/english_app/service/audio/AzureAudioAnalysisService.java` |
| B/AzureTtsService.java | `src/main/java/com/example/english_app/service/audio/AzureTtsService.java` |
| B/IpaTtsService.java | `src/main/java/com/example/english_app/service/audio/IpaTtsService.java` |
| B/PasswordResetService.java | `src/main/java/com/example/english_app/service/auth/PasswordResetService.java` |
| B/ChatAccessService.java | `src/main/java/com/example/english_app/service/chat/ChatAccessService.java` |
| B/ChatAttachmentService.java | `src/main/java/com/example/english_app/service/chat/ChatAttachmentService.java` |
| B/ChatEventListener.java | `src/main/java/com/example/english_app/service/chat/ChatEventListener.java` |
| B/ChatNotificationService.java | `src/main/java/com/example/english_app/service/chat/ChatNotificationService.java` |
| B/ChatService.java | `src/main/java/com/example/english_app/service/chat/ChatService.java` |
| B/AiCourseReviewService.java | `src/main/java/com/example/english_app/service/course/AiCourseReviewService.java` |
| B/CourseReviewService.java | `src/main/java/com/example/english_app/service/course/CourseReviewService.java` |
| B/AiTextService.java | `src/main/java/com/example/english_app/service/integration/AiTextService.java` |
| B/ImageGenerationService.java | `src/main/java/com/example/english_app/service/integration/ImageGenerationService.java` |
| B/IpaPronunciationServiceImpl.java | `src/main/java/com/example/english_app/service/ipa/IpaPronunciationServiceImpl.java` |
| B/FcmService.java | `src/main/java/com/example/english_app/service/notification/FcmService.java` |
| B/PronunciationService.java | `src/main/java/com/example/english_app/service/onboarding/PronunciationService.java` |
| B/ListeningAudioService.java | `src/main/java/com/example/english_app/service/practice/ListeningAudioService.java` |
| B/SkillExerciseGenerationService.java | `src/main/java/com/example/english_app/service/practice/SkillExerciseGenerationService.java` |
| B/CustomScenarioService.java | `src/main/java/com/example/english_app/service/speaking/CustomScenarioService.java` |
| B/SpeakingAiClient.java | `src/main/java/com/example/english_app/service/speaking/SpeakingAiClient.java` |
| B/SpeakingTranscriber.java | `src/main/java/com/example/english_app/service/speaking/SpeakingTranscriber.java` |
| B/SpeakingWorker.java | `src/main/java/com/example/english_app/service/speaking/SpeakingWorker.java` |
| B/PlanAccessService.java | `src/main/java/com/example/english_app/service/subscription/PlanAccessService.java` |
| B/PlanUsageService.java | `src/main/java/com/example/english_app/service/subscription/PlanUsageService.java` |
| B/AppStoreBillingService.java | `src/main/java/com/example/english_app/service/subscription/appstore/AppStoreBillingService.java` |
| B/AppStoreJwsVerifier.java | `src/main/java/com/example/english_app/service/subscription/appstore/AppStoreJwsVerifier.java` |
| B/StoreSubscriptionSync.java | `src/main/java/com/example/english_app/service/subscription/googleplay/StoreSubscriptionSync.java` |
| B/AnswerStream.java | `src/main/java/com/example/english_app/service/tutor/AnswerStream.java` |
| B/ConversationSummarizer.java | `src/main/java/com/example/english_app/service/tutor/ConversationSummarizer.java` |
| B/DocumentProcessor.java | `src/main/java/com/example/english_app/service/tutor/DocumentProcessor.java` |
| B/DocumentSummarizer.java | `src/main/java/com/example/english_app/service/tutor/DocumentSummarizer.java` |
| B/EmbeddingClient.java | `src/main/java/com/example/english_app/service/tutor/EmbeddingClient.java` |
| B/KnowledgeIndexer.java | `src/main/java/com/example/english_app/service/tutor/KnowledgeIndexer.java` |
| B/KnowledgeRetriever.java | `src/main/java/com/example/english_app/service/tutor/KnowledgeRetriever.java` |
| B/LearnerSnapshotService.java | `src/main/java/com/example/english_app/service/tutor/LearnerSnapshotService.java` |
| B/TutorAnswerVerifier.java | `src/main/java/com/example/english_app/service/tutor/TutorAnswerVerifier.java` |
| B/TutorChatService.java | `src/main/java/com/example/english_app/service/tutor/TutorChatService.java` |
| B/TutorDocumentService.java | `src/main/java/com/example/english_app/service/tutor/TutorDocumentService.java` |
| B/TutorLlmClient.java | `src/main/java/com/example/english_app/service/tutor/TutorLlmClient.java` |
| B/TutorOrchestrator.java | `src/main/java/com/example/english_app/service/tutor/TutorOrchestrator.java` |
| B/TutorPromptBuilder.java | `src/main/java/com/example/english_app/service/tutor/TutorPromptBuilder.java` |
| B/AccountDataPurgeService.java | `src/main/java/com/example/english_app/service/user/AccountDataPurgeService.java` |
| B/AccountDeletionService.java | `src/main/java/com/example/english_app/service/user/AccountDeletionService.java` |
| B/AccountIdentityAnonymizer.java | `src/main/java/com/example/english_app/service/user/AccountIdentityAnonymizer.java` |
| B/VocabularyGenerationService.java | `src/main/java/com/example/english_app/service/vocabulary/VocabularyGenerationService.java` |
| B/VocabularyImportProcessor.java | `src/main/java/com/example/english_app/service/vocabulary/importing/VocabularyImportProcessor.java` |
| B/application.yaml | `src/main/resources/application.yaml` |
| B/V112__teacher_student_chat.sql | `src/main/resources/db/migration/V112__teacher_student_chat.sql` |
| B/V137__ai_tutor.sql | `src/main/resources/db/migration/V137__ai_tutor.sql` |
| B/V159__apple_app_store_product_ids.sql | `src/main/resources/db/migration/V159__apple_app_store_product_ids.sql` |
| B/V168__vocabulary_arasaac_images.sql | `src/main/resources/db/migration/V168__vocabulary_arasaac_images.sql` |
| B/V169__correct_apple_pro_max_product_id.sql | `src/main/resources/db/migration/V169__correct_apple_pro_max_product_id.sql` |
| B/V172__clear_shared_and_unlicensed_vocabulary_images.sql | `src/main/resources/db/migration/V172__clear_shared_and_unlicensed_vocabulary_images.sql` |
| B/privacy-policy.html | `src/main/resources/static/legal/privacy-policy.html` |
| B/support.html | `src/main/resources/static/legal/support.html` |
| B/terms-of-service.html | `src/main/resources/static/legal/terms-of-service.html` |
| M/ci.yml | `.github/workflows/ci.yml` |
| M/Podfile | `ios/Podfile` |
| M/Podfile.lock | `ios/Podfile.lock` |
| M/project.pbxproj | `ios/Runner.xcodeproj/project.pbxproj` |
| M/AppDelegate.swift | `ios/Runner/AppDelegate.swift` |
| M/Info.plist | `ios/Runner/Info.plist` |
| M/Runner.entitlements | `ios/Runner/Runner.entitlements` |
| M/storage_module.dart | `lib/app/di/modules/storage_module.dart` |
| M/app_router.dart | `lib/app/router/app_router.dart` |
| M/chat_routes.dart | `lib/app/router/chat_routes.dart` |
| M/classroom_routes.dart | `lib/app/router/classroom_routes.dart` |
| M/tutor_routes.dart | `lib/app/router/tutor_routes.dart` |
| M/bootstrap.dart | `lib/bootstrap.dart` |
| M/build_config.dart | `lib/core/config/build_config.dart` |
| M/firebase_crash_sink.dart | `lib/core/logging/firebase_crash_sink.dart` |
| M/network_log_formatter.dart | `lib/core/network/network_log_formatter.dart` |
| M/secure_storage_service.dart | `lib/core/storage/secure_storage_service.dart` |
| M/adaptive_mapper.dart | `lib/features/adaptive_learning/data/adaptive_mapper.dart` |
| M/tutor_repository_impl.dart | `lib/features/ai_tutor/data/tutor_repository_impl.dart` |
| M/api_authentication_remote_data_source.dart | `lib/features/authentication/data/data_sources/api_authentication_remote_data_source.dart` |
| M/system_oauth_browser.dart | `lib/features/authentication/data/data_sources/system_oauth_browser.dart` |
| M/email_otp_dtos.dart | `lib/features/authentication/data/dto/email_otp_dtos.dart` |
| M/login_bloc.dart | `lib/features/authentication/presentation/bloc/login/login_bloc.dart` |
| M/login_page.dart | `lib/features/authentication/presentation/pages/login_page.dart` |
| M/register_page.dart | `lib/features/authentication/presentation/pages/register_page.dart` |
| M/show_delete_account_confirmation.dart | `lib/features/authentication/presentation/show_delete_account_confirmation.dart` |
| M/registration_legal_notice.dart | `lib/features/authentication/presentation/widgets/registration_legal_notice.dart` |
| M/chat_repository_impl.dart | `lib/features/chat/data/chat_repository_impl.dart` |
| M/classroom_pages.dart | `lib/features/classroom/presentation/pages/classroom_pages.dart` |
| M/learning_page.dart | `lib/features/learning/presentation/learning_page.dart` |
| M/firebase_push_gateway.dart | `lib/features/notifications/data/firebase_push_gateway.dart` |
| M/placement_test_repository_impl.dart | `lib/features/placement_test/data/placement_test_repository_impl.dart` |
| M/apple_billing_store.dart | `lib/features/premium/data/apple_billing_store.dart` |
| M/billing_repository_impl.dart | `lib/features/premium/data/billing_repository_impl.dart` |
| M/billing_copy.dart | `lib/features/premium/presentation/billing_copy.dart` |
| M/billing_cubit.dart | `lib/features/premium/presentation/billing_cubit.dart` |
| M/premium_page.dart | `lib/features/premium/presentation/premium_page.dart` |
| M/profile_avatar_picker.dart | `lib/features/profile/data/profile_avatar_picker.dart` |
| M/pronunciation_learning_api.dart | `lib/features/pronunciation/data/api/pronunciation_learning_api.dart` |
| M/permission_repository_impl.dart | `lib/features/pronunciation/data/repositories/permission_repository_impl.dart` |
| M/settings_account_content.dart | `lib/features/settings/presentation/widgets/settings_account_content.dart` |
| M/speaking_repository_impl.dart | `lib/features/speaking/data/repositories/speaking_repository_impl.dart` |
| M/mlkit_translation_service.dart | `lib/features/speaking/data/services/mlkit_translation_service.dart` |
| M/minigame_repository_impl.dart | `lib/features/vocabulary/data/repositories/minigame_repository_impl.dart` |
| M/read_assignment_page.dart | `lib/features/vocabulary/domain/use_cases/read_assignment_page.dart` |
| M/app_en.arb | `lib/l10n/arb/app_en.arb` |
| M/app_vi.arb | `lib/l10n/arb/app_vi.arb` |
| M/app_localizations_en.dart | `lib/l10n/generated/app_localizations_en.dart` |
| M/pubspec.lock | `pubspec.lock` |
| M/pubspec.yaml | `pubspec.yaml` |
| M/premium_page_test.dart | `test/features/premium/premium_page_test.dart` |
| M/testflight.sh | `tool/ci/testflight.sh` |
| W/ChatMessageActions.tsx | `src/components/chat/ChatMessageActions.tsx` |
| W/ChatPage.tsx | `src/pages/ChatPage.tsx` |
| W/ContentSourcesPage.tsx | `src/pages/ContentSourcesPage.tsx` |
| W/UserManagementPage.tsx | `src/pages/UserManagementPage.tsx` |
