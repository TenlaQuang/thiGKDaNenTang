# 📱 Flutter Admin Panel - User Management System

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/firebase-%23039BE5.svg?style=for-the-badge&logo=firebase)
![Status](https://img.shields.io/badge/Maintained-Yes-green)

Một ứng dụng quản lý người dùng (Admin Panel) hiện đại, bảo mật và hiệu năng cao được xây dựng bằng **Flutter** kết hợp với **Firebase Cloud Firestore**. Ứng dụng tích hợp các tính năng CRUD Real-time, bảo mật mật khẩu chuẩn công nghiệp và trợ lý ảo Chatbot thông minh.

---

## ✨ Tính Năng Nổi Bật (Key Features)

### 🔐 1. Xác Thực & Bảo Mật (Authentication & Security)
* **Đăng nhập & Đăng ký:** Giao diện hiện đại, validate dữ liệu đầu vào chặt chẽ (Email Regex).
* **Mã hóa mật khẩu (Hashing):** Sử dụng thuật toán **Bcrypt** để mã hóa mật khẩu trước khi lưu xuống Database, đảm bảo an toàn tuyệt đối (không lưu plain-text).
* **Loading State:** Xử lý UX mượt mà với trạng thái loading khi đang xử lý tác vụ.

### 👥 2. Quản Lý Người Dùng (User Management - CRUD)
* **Real-time Updates:** Sử dụng `StreamBuilder` để cập nhật danh sách người dùng ngay lập tức khi có thay đổi từ Firestore.
* **Thêm người dùng:** Upload ảnh đại diện, tự động nén ảnh để tối ưu dung lượng.
* **Sửa & Xóa:** Cập nhật thông tin hoặc xóa người dùng với hộp thoại xác nhận an toàn.
* **Giao diện thẻ (Card UI):** Hiển thị thông tin dạng thẻ bo góc hiện đại, Avatar tự động tạo chữ cái đầu nếu không có ảnh.

### 🔍 3. Tìm Kiếm Thông Minh (Smart Search)
* **Instant Search:** Lọc danh sách người dùng theo **Tên** hoặc **Email** ngay khi gõ phím.
* **Client-side Filtering:** Tốc độ phản hồi tức thì, không cần query lại database.

### 🤖 4. Trợ Lý Ảo (Help Chatbot)
* **Floating Action Button:** Tích hợp nút Chatbot ngay tại màn hình chính.
* **Modal Bottom Sheet:** Cửa sổ chat dạng trượt (Sheet) hiện đại, không che khuất nội dung.
* **Auto-Reply:** Bot tự động trả lời các câu hỏi về chức năng (Thêm, Sửa, Xóa...) và giao tiếp xã giao cơ bản.
* **Gửi Ảnh:** Hỗ trợ tính năng đính kèm ảnh trong khung chat.

---

## 🛠️ Công Nghệ Sử Dụng (Tech Stack)

* **Frontend:** Flutter (Dart)
* **Backend:** Firebase (Cloud Firestore, Authentication)
* **State Management:** `setState` (Phù hợp cho project quy mô vừa)
* **Các thư viện chính (Dependencies):**
    * `cloud_firestore`, `firebase_auth`, `firebase_core`: Kết nối Firebase.
    * `bcrypt`: Mã hóa mật khẩu an toàn.
    * `image_picker`: Chọn ảnh từ thư viện máy.
    * `image`: Nén và xử lý ảnh.

---

## 📸 Ảnh Demo (Screenshots)

| Màn hình Đăng nhập | Màn hình Admin (Home) |
|:---:|:---:|
| <img src="screenshots/login.png" width="250"> | <img src="screenshots/home.png" width="250"> |

| Chức năng Thêm/Sửa | Chatbot Trợ giúp |
|:---:|:---:|
| <img src="screenshots/add_user.png" width="250"> | <img src="screenshots/chatbot.png" width="250"> |

*(Lưu ý: Thay thế đường dẫn ảnh bằng ảnh thực tế của project)*

---

## 🚀 Cài Đặt & Chạy (Installation)

### Yêu cầu tiên quyết
* Flutter SDK (phiên bản mới nhất)
* Tài khoản Firebase & File cấu hình (`google-services.json` cho Android hoặc `GoogleService-Info.plist` cho iOS).

### Các bước thực hiện

1.  **Clone dự án:**
    ```bash
    git clone [https://github.com/username/admin-panel-flutter.git](https://github.com/username/admin-panel-flutter.git)
    cd admin-panel-flutter
    ```

2.  **Cài đặt thư viện:**
    ```bash
    flutter pub get
    ```

3.  **Cấu hình Firebase:**
    * Thêm file `google-services.json` vào thư mục `android/app/`.
    * (Hoặc dùng FlutterFire CLI để configure).

4.  **Chạy ứng dụng:**
    ```bash
    flutter run
    ```

---

## 📂 Cấu Trúc Thư Mục (Folder Structure)
