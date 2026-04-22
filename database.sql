
-- 1. สร้างตารางเก็บข้อมูลผู้ใช้งาน (Users)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fullname VARCHAR(100) NOT NULL COMMENT 'ชื่อ-นามสกุล',
    email VARCHAR(100) NOT NULL UNIQUE COMMENT 'อีเมล (ใช้สำหรับล็อกอิน)',
    password_hash VARCHAR(255) NOT NULL COMMENT 'รหัสผ่านที่ถูกเข้ารหัสแล้ว',
    role ENUM('user', 'admin') DEFAULT 'user' COMMENT 'สิทธิ์การใช้งาน',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'วันที่สมัครสมาชิก'
);

-- 2. สร้างตารางเก็บข้อมูลการแจ้งเหตุ (Reports)
CREATE TABLE reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT COMMENT 'ไอดีผู้แจ้งเหตุ (อ้างอิงจากตาราง users)',
    report_type VARCHAR(50) NOT NULL COMMENT 'ประเภท (เช่น ไฟป่า, ควันมาก)',
    latitude DECIMAL(10, 8) NOT NULL COMMENT 'ละติจูด (พิกัดแนวตั้ง)',
    longitude DECIMAL(11, 8) NOT NULL COMMENT 'ลองจิจูด (พิกัดแนวนอน)',
    details TEXT COMMENT 'รายละเอียดเพิ่มเติม',
    image_url VARCHAR(255) COMMENT 'พาร์ทไฟล์รูปภาพหลักฐาน',
    status ENUM('pending', 'verified', 'resolved') DEFAULT 'pending' COMMENT 'สถานะ (รอตรวจสอบ, ยืนยันแล้ว, จัดการแล้ว)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'เวลาที่แจ้งเหตุ',
    
    -- เชื่อมโยง user_id กับตาราง users
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- 3. ทดลองเพิ่มข้อมูล (Mock Data)
-- เพิ่มข้อมูลผู้ใช้งานจำลอง (รหัสผ่านในระบบจริงต้องเข้ารหัสด้วย bcrypt/argon2)
INSERT INTO users (fullname, email, password_hash, role) 
VALUES 
('สมชาย รักป่า', 'user@email.com', '12345678', 'user'),
('สมหญิง ดูแลป่า (เจ้าหน้าที่)', 'admin@wildfire.go.th', 'admin1234', 'admin');

-- เพิ่มข้อมูลแจ้งเหตุจำลอง (ใช้พิกัดที่ใกล้เคียงกับในโค้ดแผนที่ของคุณ)
INSERT INTO reports (user_id, report_type, latitude, longitude, details, image_url, status) 
VALUES 
(1, 'ไฟป่า', 14.08000000, 100.61000000, 'พบกลุ่มควันและเปลวไฟบริเวณเชิงเขา ลมแรงมาก', '/uploads/mock-fire1.jpg', 'verified'),
(1, 'ควันมาก', 14.06500000, 100.61500000, 'มีควันลอยเข้ามาในหมู่บ้าน หายใจลำบาก', NULL, 'pending');

-- ==========================================
-- ตัวอย่างคำสั่งเรียกดูข้อมูล:
-- ==========================================
-- ดูผู้ใช้งานทั้งหมด:
-- SELECT * FROM users;

-- ดูรายการแจ้งเหตุพร้อมชื่อผู้แจ้ง:
-- SELECT r.id, r.report_type, r.latitude, r.longitude, r.status, u.fullname 
-- FROM reports r LEFT JOIN users u ON r.user_id = u.id;

-- ==========================================
-- คำสั่ง SQL สำหรับส่วนของเจ้าหน้าที่ (Admin Dashboard):
-- ==========================================

-- 1. แอดมินเรียกดูรายการแจ้งเหตุที่ "รอตรวจสอบ" เรียงจากใหม่ไปเก่า:
-- SELECT * FROM reports WHERE status = 'pending' ORDER BY created_at DESC;

-- 2. แอดมินกดปุ่ม "ยืนยันเหตุการณ์" (เปลี่ยนสถานะจาก pending เป็น verified):
-- UPDATE reports SET status = 'verified' WHERE id = 2;