/* =====================================================
   DO AN CO SO DU LIEU - QUAN LY BENH VIEN (SQL Server)
   ===================================================== */

-- =====================================================
-- PHAN 1: TAO DATABASE
-- =====================================================
USE master;
GO
IF DB_ID('QuanLyBenhVien') IS NOT NULL
BEGIN
    ALTER DATABASE QuanLyBenhVien SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLyBenhVien;
END
GO
CREATE DATABASE QuanLyBenhVien;
GO
USE QuanLyBenhVien;
GO

-- =====================================================
-- PHAN 2: TAO BANG
-- =====================================================
CREATE TABLE Khoa (
    MaKhoa   INT IDENTITY(1,1) PRIMARY KEY,
    TenKhoa  NVARCHAR(100) NOT NULL UNIQUE,
    SDT      VARCHAR(15)
);

CREATE TABLE BacSi (
    MaBS       INT IDENTITY(1,1) PRIMARY KEY,
    HoTen      NVARCHAR(100) NOT NULL,
    GioiTinh   NVARCHAR(3) CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    NgaySinh   DATE,
    SDT        VARCHAR(15) UNIQUE,
    ChuyenMon  NVARCHAR(100),
    MaKhoa     INT NOT NULL,
    FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa)
);

CREATE TABLE BenhNhan (
    MaBN      INT IDENTITY(1,1) PRIMARY KEY,
    HoTen     NVARCHAR(100) NOT NULL,
    GioiTinh  NVARCHAR(3) CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    NgaySinh  DATE,
    DiaChi    NVARCHAR(200),
    SDT       VARCHAR(15),
    SoBHYT    VARCHAR(20) NULL
);

CREATE TABLE Phong (
    MaPhong   INT IDENTITY(1,1) PRIMARY KEY,
    TenPhong  NVARCHAR(50) NOT NULL,
    LoaiPhong NVARCHAR(50),                -- Thuong, VIP, Cap cuu...
    SoGiuong  INT CHECK (SoGiuong > 0),
    MaKhoa    INT NOT NULL,
    FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa)
);

CREATE TABLE PhieuKham (
    MaPK       INT IDENTITY(1,1) PRIMARY KEY,
    MaBN       INT NOT NULL,
    MaBS       INT NOT NULL,
    NgayKham   DATETIME DEFAULT GETDATE(),
    TrieuChung NVARCHAR(300),
    ChanDoan   NVARCHAR(300),
    TrangThai  NVARCHAR(30) DEFAULT N'Đang khám',
    FOREIGN KEY (MaBN) REFERENCES BenhNhan(MaBN),
    FOREIGN KEY (MaBS) REFERENCES BacSi(MaBS)
);

CREATE TABLE Thuoc (
    MaThuoc    INT IDENTITY(1,1) PRIMARY KEY,
    TenThuoc   NVARCHAR(100) NOT NULL,
    DonViTinh  NVARCHAR(20),
    DonGia     DECIMAL(18,2) CHECK (DonGia > 0),
    SoLuongTon INT DEFAULT 0 CHECK (SoLuongTon >= 0)
);

CREATE TABLE DonThuoc (                    -- chi tiet thuoc cua phieu kham
    MaPK     INT,
    MaThuoc  INT,
    SoLuong  INT CHECK (SoLuong > 0),
    LieuDung NVARCHAR(200),
    PRIMARY KEY (MaPK, MaThuoc),
    FOREIGN KEY (MaPK) REFERENCES PhieuKham(MaPK),
    FOREIGN KEY (MaThuoc) REFERENCES Thuoc(MaThuoc)
);

CREATE TABLE DichVu (
    MaDV   INT IDENTITY(1,1) PRIMARY KEY,
    TenDV  NVARCHAR(100) NOT NULL,
    DonGia DECIMAL(18,2) CHECK (DonGia >= 0)
);

CREATE TABLE ChiTietDichVu (
    MaPK    INT,
    MaDV    INT,
    SoLuong INT DEFAULT 1 CHECK (SoLuong > 0),
    PRIMARY KEY (MaPK, MaDV),
    FOREIGN KEY (MaPK) REFERENCES PhieuKham(MaPK),
    FOREIGN KEY (MaDV) REFERENCES DichVu(MaDV)
);

CREATE TABLE NhapVien (
    MaNV     INT IDENTITY(1,1) PRIMARY KEY,
    MaBN     INT NOT NULL,
    MaPhong  INT NOT NULL,
    NgayVao  DATE NOT NULL DEFAULT GETDATE(),
    NgayRa   DATE NULL,
    LyDo     NVARCHAR(200),
    FOREIGN KEY (MaBN) REFERENCES BenhNhan(MaBN),
    FOREIGN KEY (MaPhong) REFERENCES Phong(MaPhong),
    CHECK (NgayRa IS NULL OR NgayRa >= NgayVao)
);

CREATE TABLE HoaDon (
    MaHD      INT IDENTITY(1,1) PRIMARY KEY,
    MaPK      INT NOT NULL UNIQUE,
    NgayLap   DATE DEFAULT GETDATE(),
    TongTien  DECIMAL(18,2) DEFAULT 0,
    TrangThai NVARCHAR(30) DEFAULT N'Chưa thanh toán',
    FOREIGN KEY (MaPK) REFERENCES PhieuKham(MaPK)
);
GO

-- =====================================================
-- PHAN 3: DU LIEU MAU
-- =====================================================
-- Luu y: chi chay phan nay MOT LAN sau khi tao bang.
-- Muon chay lai -> chay lai tu PHAN 1 (script tu xoa va tao lai database).
-- So dong: Khoa 10, BacSi 20, BenhNhan 30, Phong 20, Thuoc 25, DichVu 20,
--          PhieuKham 30, DonThuoc 52, ChiTietDichVu 73, NhapVien 20.

INSERT INTO Khoa (TenKhoa, SDT) VALUES
(N'Khoa Nội',            '02431110001'),
(N'Khoa Ngoại',          '02431110002'),
(N'Khoa Nhi',            '02431110003'),
(N'Khoa Sản',            '02431110004'),
(N'Khoa Cấp cứu',        '02431110005'),
(N'Khoa Tim mạch',       '02431110006'),
(N'Khoa Thần kinh',      '02431110007'),
(N'Khoa Mắt',            '02431110008'),
(N'Khoa Tai Mũi Họng',   '02431110009'),
(N'Khoa Da liễu',        '02431110010');

INSERT INTO BacSi (HoTen, GioiTinh, NgaySinh, SDT, ChuyenMon, MaKhoa) VALUES
(N'Nguyễn Văn Hùng',   N'Nam', '1978-05-12', '0901000001', N'Tim mạch', 1),
(N'Trần Thị Lan',      N'Nữ',  '1982-09-20', '0901000002', N'Tiêu hóa', 1),
(N'Lê Quang Minh',     N'Nam', '1975-02-03', '0901000003', N'Chấn thương chỉnh hình', 2),
(N'Phạm Thu Hà',       N'Nữ',  '1985-11-30', '0901000004', N'Nhi tổng quát', 3),
(N'Hoàng Thị Mai',     N'Nữ',  '1980-07-18', '0901000005', N'Sản phụ khoa', 4),
(N'Đỗ Anh Tuấn',       N'Nam', '1988-01-25', '0901000006', N'Hồi sức cấp cứu', 5),
(N'Vũ Đức Thắng',      N'Nam', '1979-03-09', '0901000007', N'Tim mạch can thiệp', 6),
(N'Ngô Thanh Hương',   N'Nữ',  '1983-12-14', '0901000008', N'Siêu âm tim', 6),
(N'Bùi Quốc Khánh',    N'Nam', '1977-06-21', '0901000009', N'Thần kinh', 7),
(N'Đinh Thị Ngọc',     N'Nữ',  '1986-04-02', '0901000010', N'Đột quỵ', 7),
(N'Phan Minh Đức',     N'Nam', '1981-08-17', '0901000011', N'Nhãn khoa', 8),
(N'Lý Thị Thu',        N'Nữ',  '1984-10-05', '0901000012', N'Khúc xạ', 8),
(N'Trương Văn Long',   N'Nam', '1976-01-29', '0901000013', N'Tai Mũi Họng', 9),
(N'Dương Thị Hạnh',    N'Nữ',  '1987-09-11', '0901000014', N'Tai Mũi Họng nhi', 9),
(N'Cao Văn Sơn',       N'Nam', '1982-02-23', '0901000015', N'Da liễu', 10),
(N'Hồ Thị Yến',        N'Nữ',  '1989-05-30', '0901000016', N'Thẩm mỹ da', 10),
(N'Nguyễn Hữu Phước',  N'Nam', '1974-11-08', '0901000017', N'Phẫu thuật tổng quát', 2),
(N'Lê Thị Bích',       N'Nữ',  '1981-07-26', '0901000018', N'Nội tiết', 1),
(N'Trần Quang Vinh',   N'Nam', '1990-03-15', '0901000019', N'Cấp cứu ngoại viện', 5),
(N'Phạm Thị Oanh',     N'Nữ',  '1983-06-04', '0901000020', N'Nhi hô hấp', 3);

INSERT INTO BenhNhan (HoTen, GioiTinh, NgaySinh, DiaChi, SDT, SoBHYT) VALUES
(N'Nguyễn Văn An',    N'Nam', '1990-03-15', N'Thanh Xuân, Hà Nội',   '0912000001', 'DN4010000001'),
(N'Trần Thị Bình',    N'Nữ',  '1985-08-22', N'Cầu Giấy, Hà Nội',     '0912000002', 'DN4010000002'),
(N'Lê Minh Châu',     N'Nữ',  '2018-12-01', N'Hà Đông, Hà Nội',      '0912000003', NULL),
(N'Phạm Quốc Dũng',   N'Nam', '1965-04-10', N'Hoàn Kiếm, Hà Nội',    '0912000004', 'DN4010000004'),
(N'Vũ Thị Em',        N'Nữ',  '1995-06-18', N'Long Biên, Hà Nội',    '0912000005', NULL),
(N'Đặng Văn Phúc',    N'Nam', '1972-10-05', N'Đống Đa, Hà Nội',      '0912000006', 'DN4010000006'),
(N'Hoàng Văn Giang',  N'Nam', '1988-02-19', N'Tây Hồ, Hà Nội',       '0912000007', 'DN4010000007'),
(N'Ngô Thị Hà',       N'Nữ',  '1992-07-07', N'Hai Bà Trưng, Hà Nội', '0912000008', 'DN4010000008'),
(N'Phạm Gia Huy',     N'Nam', '2015-05-21', N'Nam Từ Liêm, Hà Nội',  '0912000009', NULL),
(N'Lê Thị Ích',       N'Nữ',  '1958-09-13', N'Ba Đình, Hà Nội',      '0912000010', 'DN4010000010'),
(N'Trần Văn Kiên',    N'Nam', '1969-12-03', N'Thanh Trì, Hà Nội',    '0912000011', 'DN4010000011'),
(N'Đỗ Thị Lụa',       N'Nữ',  '1998-01-27', N'Hoàng Mai, Hà Nội',    '0912000012', NULL),
(N'Nguyễn Minh Mẫn',  N'Nam', '1983-04-16', N'Gia Lâm, Hà Nội',      '0912000013', 'DN4010000013'),
(N'Vũ Thị Nga',       N'Nữ',  '1976-08-29', N'Cầu Giấy, Hà Nội',     '0912000014', 'DN4010000014'),
(N'Bùi Văn Phong',    N'Nam', '2002-11-11', N'Đan Phượng, Hà Nội',   '0912000015', NULL),
(N'Đinh Thị Quyên',   N'Nữ',  '1990-06-06', N'Thanh Xuân, Hà Nội',   '0912000016', 'DN4010000016'),
(N'Lương Văn Sáng',   N'Nam', '1954-03-30', N'Hà Đông, Hà Nội',      '0912000017', 'DN4010000017'),
(N'Hồ Thị Thảo',      N'Nữ',  '2020-02-14', N'Long Biên, Hà Nội',    '0912000018', NULL),
(N'Phan Văn Tín',     N'Nam', '1987-10-22', N'Đống Đa, Hà Nội',      '0912000019', 'DN4010000019'),
(N'Mai Thị Uyên',     N'Nữ',  '1994-12-09', N'Bắc Từ Liêm, Hà Nội',  '0912000020', 'DN4010000020'),
(N'Cao Văn Vinh',     N'Nam', '1979-05-05', N'Hoàng Mai, Hà Nội',    '0912000021', NULL),
(N'Tạ Thị Xuân',      N'Nữ',  '1963-07-18', N'Ba Đình, Hà Nội',      '0912000022', 'DN4010000022'),
(N'Lâm Văn Yên',      N'Nam', '2010-09-25', N'Thạch Thất, Hà Nội',   '0912000023', NULL),
(N'Kiều Thị Ánh',     N'Nữ',  '1985-03-12', N'Hà Đông, Hà Nội',      '0912000024', 'DN4010000024'),
(N'Chu Văn Bảo',      N'Nam', '1971-01-08', N'Hoàn Kiếm, Hà Nội',    '0912000025', 'DN4010000025'),
(N'Đoàn Thị Cúc',     N'Nữ',  '2000-10-31', N'Cầu Giấy, Hà Nội',     '0912000026', NULL),
(N'Thái Văn Đạt',     N'Nam', '1993-08-04', N'Tây Hồ, Hà Nội',       '0912000027', 'DN4010000027'),
(N'Âu Thị Diệp',      N'Nữ',  '1966-04-20', N'Hai Bà Trưng, Hà Nội', '0912000028', 'DN4010000028'),
(N'Mạc Văn Phát',     N'Nam', '1989-06-13', N'Thanh Xuân, Hà Nội',   '0912000029', NULL),
(N'Quách Thị Giang',  N'Nữ',  '2005-02-02', N'Đống Đa, Hà Nội',      '0912000030', 'DN4010000030');

INSERT INTO Phong (TenPhong, LoaiPhong, SoGiuong, MaKhoa) VALUES
(N'P101',  N'Thường',  4, 1),
(N'P102',  N'VIP',     1, 1),
(N'P201',  N'Thường',  6, 2),
(N'P301',  N'Thường',  4, 3),
(N'P401',  N'VIP',     2, 4),
(N'P103',  N'Thường',  4, 1),
(N'P202',  N'VIP',     2, 2),
(N'P203',  N'Thường',  6, 2),
(N'P302',  N'VIP',     2, 3),
(N'P303',  N'Thường',  4, 3),
(N'P402',  N'Thường',  4, 4),
(N'P501',  N'Cấp cứu', 6, 5),
(N'P502',  N'Cấp cứu', 6, 5),
(N'P601',  N'Thường',  4, 6),
(N'P602',  N'VIP',     1, 6),
(N'P701',  N'Thường',  4, 7),
(N'P702',  N'VIP',     2, 7),
(N'P801',  N'Thường',  4, 8),
(N'P901',  N'Thường',  4, 9),
(N'P1001', N'Thường',  4, 10);

INSERT INTO Thuoc (TenThuoc, DonViTinh, DonGia, SoLuongTon) VALUES
(N'Paracetamol 500mg',     N'Viên', 1500,  500),
(N'Amoxicillin 500mg',     N'Viên', 3000,  300),
(N'Omeprazole 20mg',       N'Viên', 4000,  200),
(N'Vitamin C 500mg',       N'Viên', 1000,  400),
(N'Ibuprofen 400mg',       N'Viên', 2500,  250),
(N'Cetirizine 10mg',       N'Viên', 1200,  300),
(N'Loratadine 10mg',       N'Viên', 1800,  250),
(N'Metformin 500mg',       N'Viên', 1500,  400),
(N'Amlodipine 5mg',        N'Viên', 2000,  350),
(N'Atorvastatin 20mg',     N'Viên', 3500,  300),
(N'Losartan 50mg',         N'Viên', 2800,  300),
(N'Salbutamol xịt',        N'Lọ',   45000, 80),
(N'Oresol',                N'Gói',  3000,  200),
(N'Cefuroxime 500mg',      N'Viên', 6000,  200),
(N'Azithromycin 500mg',    N'Viên', 9000,  150),
(N'Diclofenac 50mg',       N'Viên', 1800,  300),
(N'Domperidone 10mg',      N'Viên', 1500,  300),
(N'Smecta',                N'Gói',  4500,  250),
(N'Nước muối sinh lý 0.9%', N'Chai', 8000, 150),
(N'Betadine 10%',          N'Lọ',   25000, 60),
(N'Dexamethasone 4mg',     N'Ống',  6000,  120),
(N'Vitamin B1',            N'Viên', 800,   500),
(N'Sắt Fumarat',           N'Viên', 2200,  250),
(N'Canxi D3',              N'Viên', 2500,  300),
(N'Gaviscon',              N'Gói',  7000,  200);

INSERT INTO DichVu (TenDV, DonGia) VALUES
(N'Khám bệnh',                150000),
(N'Xét nghiệm máu',           200000),
(N'Siêu âm',                  250000),
(N'Chụp X-quang',             300000),
(N'Điện tim (ECG)',           180000),
(N'Xét nghiệm nước tiểu',     120000),
(N'Chụp CT',                  1200000),
(N'Chụp MRI',                 2500000),
(N'Nội soi dạ dày',           800000),
(N'Đo điện não đồ',           400000),
(N'Đo chức năng hô hấp',      350000),
(N'Khám mắt chuyên khoa',     200000),
(N'Đo thị lực',               80000),
(N'Nội soi tai mũi họng',     300000),
(N'Khám da liễu',             180000),
(N'Tiêm phòng',               100000),
(N'Khám thai định kỳ',        220000),
(N'Xét nghiệm đường huyết',   60000),
(N'Cấp cứu ban đầu',          500000),
(N'Băng bó, khâu vết thương', 350000);

INSERT INTO PhieuKham (MaBN, MaBS, NgayKham, TrieuChung, ChanDoan, TrangThai) VALUES
(1,  1,  '2026-12-01 08:30', N'Đau ngực, khó thở',            N'Nghi rối loạn nhịp tim',       N'Hoàn thành'),
(2,  2,  '2026-12-02 09:15', N'Đau bụng, ợ chua',             N'Viêm dạ dày',                  N'Hoàn thành'),
(3,  4,  '2026-12-03 10:00', N'Sốt cao, ho',                  N'Viêm họng cấp',                N'Hoàn thành'),
(4,  3,  '2026-12-04 14:20', N'Đau khớp gối',                 N'Thoái hóa khớp',               N'Hoàn thành'),
(5,  5,  '2026-12-05 08:00', N'Khám thai định kỳ',            N'Thai bình thường',             N'Hoàn thành'),
(6,  1,  '2026-12-08 15:45', N'Huyết áp cao, chóng mặt',      N'Tăng huyết áp',                N'Đang khám'),
(7,  7,  '2026-12-02 08:10', N'Đau thắt ngực khi gắng sức',   N'Bệnh mạch vành',               N'Hoàn thành'),
(8,  18, '2026-12-02 10:40', N'Khát nhiều, sụt cân',          N'Đái tháo đường type 2',        N'Hoàn thành'),
(9,  20, '2026-12-03 08:50', N'Ho kéo dài, khò khè',          N'Viêm phế quản',                N'Hoàn thành'),
(10, 9,  '2026-12-03 14:00', N'Đau đầu, tê tay chân',         N'Thiếu máu não thoáng qua',     N'Hoàn thành'),
(11, 17, '2026-12-04 09:30', N'Đau bụng hố chậu phải',        N'Viêm ruột thừa',               N'Hoàn thành'),
(12, 15, '2026-12-05 10:15', N'Ngứa, nổi mẩn đỏ',             N'Viêm da dị ứng',               N'Hoàn thành'),
(13, 13, '2026-12-06 08:40', N'Đau họng, nghẹt mũi',          N'Viêm xoang',                   N'Hoàn thành'),
(14, 2,  '2026-12-07 09:00', N'Đầy bụng, buồn nôn',           N'Rối loạn tiêu hóa',            N'Hoàn thành'),
(15, 19, '2026-12-07 22:30', N'Chấn thương do tai nạn xe máy', N'Gãy xương cẳng tay',          N'Hoàn thành'),
(16, 5,  '2026-12-08 08:20', N'Trễ kinh, buồn nôn',           N'Thai 8 tuần',                  N'Hoàn thành'),
(17, 1,  '2026-12-09 09:10', N'Khó thở, phù chân',            N'Suy tim',                      N'Hoàn thành'),
(18, 4,  '2026-12-09 15:30', N'Sốt, tiêu chảy',               N'Viêm dạ dày ruột cấp',         N'Hoàn thành'),
(19, 11, '2026-12-10 08:45', N'Mờ mắt, đỏ mắt',               N'Viêm kết mạc',                 N'Hoàn thành'),
(20, 5,  '2026-12-11 10:00', N'Khám thai tuần 28',            N'Thai phát triển bình thường',  N'Hoàn thành'),
(21, 3,  '2026-12-12 14:10', N'Đau lưng, tê chân',            N'Thoát vị đĩa đệm',             N'Hoàn thành'),
(22, 8,  '2026-12-14 09:25', N'Hồi hộp, mệt mỏi',             N'Rung nhĩ',                     N'Hoàn thành'),
(23, 14, '2026-12-15 08:35', N'Đau tai, sốt nhẹ',             N'Viêm tai giữa',                N'Hoàn thành'),
(24, 16, '2026-12-16 10:20', N'Mụn viêm, da dầu',             N'Mụn trứng cá',                 N'Hoàn thành'),
(1,  1,  '2026-12-18 09:00', N'Đau ngực tái phát',            N'Rối loạn nhịp tim, theo dõi',  N'Hoàn thành'),
(4,  3,  '2026-12-24 09:00', N'Đau khớp gối, sưng',           N'Thoái hóa khớp, tái khám',     N'Đang khám'),
(6,  1,  '2026-12-24 10:30', N'Huyết áp cao, tái khám',       N'Tăng huyết áp, tái khám',      N'Đang khám'),
(25, 10, '2026-12-27 08:15', N'Đột ngột yếu nửa người',       N'Nghi đột quỵ não',             N'Đang khám'),
(26, 12, '2026-12-27 09:40', N'Nhìn mờ, mỏi mắt',             N'Tật khúc xạ',                  N'Đang khám'),
(27, 6,  '2026-12-28 07:50', N'Nôn nhiều sau bữa ăn',         N'Ngộ độc thực phẩm cấp',        N'Đang khám');

-- Don thuoc. Phan nay chay TRUOC khi tao trigger (Phan 7) nen ton kho chua bi tru.
-- Sau khi co trigger, moi lan ke don moi se tu dong tru ton kho.
INSERT INTO DonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES
(1,  1,  10, N'2 viên/ngày, sau ăn'),
(2,  3,  14, N'1 viên/ngày, trước ăn sáng'),
(2,  4,  14, N'1 viên/ngày'),
(2,  25, 14, N'1 gói/lần, sau ăn'),
(3,  1,  10, N'1 viên/lần, khi sốt'),
(3,  2,  15, N'3 viên/ngày'),
(4,  5,  20, N'2 viên/ngày, sau ăn'),
(5,  23, 30, N'1 viên/ngày, sau ăn'),
(5,  24, 30, N'1 viên/ngày'),
(6,  9,  30, N'1 viên/ngày, buổi sáng'),
(7,  9,  30, N'1 viên/ngày, buổi sáng'),
(7,  10, 30, N'1 viên/ngày, buổi tối'),
(8,  8,  60, N'2 viên/ngày, sau ăn'),
(9,  14, 10, N'2 viên/ngày, sau ăn'),
(9,  12, 1,  N'Xịt khi khó thở'),
(9,  6,  7,  N'1 viên/ngày, buổi tối'),
(10, 9,  30, N'1 viên/ngày, buổi sáng'),
(10, 10, 30, N'1 viên/ngày, buổi tối'),
(11, 16, 10, N'2 viên/ngày, sau ăn'),
(11, 2,  15, N'3 viên/ngày'),
(12, 6,  10, N'1 viên/ngày'),
(12, 7,  10, N'1 viên/ngày'),
(13, 15, 3,  N'1 viên/ngày'),
(13, 19, 2,  N'Nhỏ mũi 3 lần/ngày'),
(14, 17, 14, N'1 viên/ngày, trước ăn'),
(14, 18, 14, N'1 gói/lần, 2 lần/ngày'),
(15, 5,  20, N'2 viên/ngày, sau ăn'),
(15, 16, 10, N'1 viên/ngày'),
(15, 20, 1,  N'Sát khuẩn vết thương'),
(16, 23, 30, N'1 viên/ngày, sau ăn'),
(16, 24, 30, N'1 viên/ngày'),
(17, 11, 30, N'1 viên/ngày'),
(17, 9,  30, N'1 viên/ngày, buổi sáng'),
(18, 13, 10, N'Pha 1 gói với nước, uống sau mỗi lần tiêu chảy'),
(18, 18, 15, N'1 gói/lần, 3 lần/ngày'),
(19, 19, 2,  N'Nhỏ mắt 4 lần/ngày'),
(19, 22, 14, N'1 viên/ngày'),
(20, 23, 60, N'2 viên/ngày'),
(20, 24, 60, N'2 viên/ngày'),
(21, 16, 20, N'2 viên/ngày, sau ăn'),
(21, 22, 30, N'1 viên/ngày'),
(22, 9,  30, N'1 viên/ngày, buổi sáng'),
(22, 10, 30, N'1 viên/ngày, buổi tối'),
(23, 14, 10, N'2 viên/ngày, sau ăn'),
(23, 1,  10, N'1 viên/lần, khi sốt'),
(24, 2,  14, N'2 viên/ngày'),
(24, 22, 30, N'1 viên/ngày'),
(25, 9,  30, N'1 viên/ngày, buổi sáng'),
(25, 11, 30, N'1 viên/ngày'),
(26, 5,  20, N'2 viên/ngày, sau ăn'),
(26, 24, 30, N'1 viên/ngày'),
(27, 11, 30, N'1 viên/ngày');

INSERT INTO ChiTietDichVu (MaPK, MaDV) VALUES
(1, 1), (1, 5),
(2, 1), (2, 3),
(3, 1), (3, 2),
(4, 1), (4, 4),
(5, 1), (5, 3),
(6, 1), (6, 5), (6, 18),
(7, 1), (7, 5), (7, 3),
(8, 1), (8, 18), (8, 2),
(9, 1), (9, 11), (9, 4),
(10, 1), (10, 10), (10, 8),
(11, 1), (11, 3), (11, 2),
(12, 1), (12, 15),
(13, 1), (13, 14),
(14, 1), (14, 9),
(15, 19), (15, 4), (15, 20),
(16, 1), (16, 17), (16, 3),
(17, 1), (17, 5), (17, 3),
(18, 1), (18, 2), (18, 6),
(19, 12), (19, 13),
(20, 17), (20, 3),
(21, 1), (21, 7),
(22, 1), (22, 5), (22, 2),
(23, 1), (23, 14),
(24, 15), (24, 16),
(25, 1), (25, 5),
(26, 1), (26, 4),
(27, 1), (27, 18),
(28, 19), (28, 7), (28, 10),
(29, 12), (29, 13),
(30, 19), (30, 2), (30, 6);

INSERT INTO NhapVien (MaBN, MaPhong, NgayVao, NgayRa, LyDo) VALUES
(4,  3,  '2026-12-04', '2026-12-09', N'Theo dõi, điều trị thoái hóa khớp'),
(1,  1,  '2026-12-06', NULL,         N'Theo dõi rối loạn nhịp tim'),
(7,  14, '2026-12-02', '2026-12-06', N'Điều trị bệnh mạch vành'),
(8,  1,  '2026-12-03', '2026-12-08', N'Kiểm soát đường huyết'),
(10, 16, '2026-12-03', '2026-12-07', N'Theo dõi thiếu máu não thoáng qua'),
(11, 3,  '2026-12-04', '2026-12-08', N'Phẫu thuật ruột thừa'),
(13, 19, '2026-12-06', '2026-12-09', N'Điều trị viêm xoang'),
(15, 7,  '2026-12-07', '2026-12-14', N'Điều trị gãy xương cẳng tay'),
(16, 11, '2026-12-08', '2026-12-10', N'Theo dõi thai kỳ'),
(17, 1,  '2026-12-09', '2026-12-15', N'Điều trị suy tim'),
(18, 4,  '2026-12-09', '2026-12-12', N'Bù nước, điều trị tiêu chảy'),
(21, 8,  '2026-12-12', '2026-12-19', N'Điều trị thoát vị đĩa đệm'),
(22, 14, '2026-12-14', '2026-12-18', N'Theo dõi rung nhĩ'),
(23, 10, '2026-12-15', '2026-12-18', N'Điều trị viêm tai giữa'),
(4,  3,  '2026-12-24', NULL,         N'Đau khớp gối, theo dõi điều trị'),
(6,  15, '2026-12-24', NULL,         N'Theo dõi huyết áp'),
(9,  9,  '2026-12-26', NULL,         N'Điều trị viêm phế quản'),
(25, 17, '2026-12-27', NULL,         N'Nghi đột quỵ, theo dõi'),
(30, 5,  '2026-12-27', NULL,         N'Theo dõi sau sinh'),
(27, 12, '2026-12-28', NULL,         N'Theo dõi ngộ độc thực phẩm');
GO

-- =====================================================
-- PHAN 4: FUNCTION
-- =====================================================
-- Tien thuoc cua 1 phieu kham
CREATE FUNCTION fn_TienThuoc (@MaPK INT)
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN ISNULL((SELECT SUM(dt.SoLuong * t.DonGia)
                   FROM DonThuoc dt JOIN Thuoc t ON dt.MaThuoc = t.MaThuoc
                   WHERE dt.MaPK = @MaPK), 0);
END;
GO

-- Tien dich vu cua 1 phieu kham
CREATE FUNCTION fn_TienDichVu (@MaPK INT)
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN ISNULL((SELECT SUM(ct.SoLuong * d.DonGia)
                   FROM ChiTietDichVu ct JOIN DichVu d ON ct.MaDV = d.MaDV
                   WHERE ct.MaPK = @MaPK), 0);
END;
GO

-- Tinh tuoi benh nhan
CREATE FUNCTION fn_Tuoi (@NgaySinh DATE)
RETURNS INT
AS
BEGIN
    RETURN DATEDIFF(YEAR, @NgaySinh, GETDATE())
           - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, @NgaySinh, GETDATE()), @NgaySinh) > GETDATE()
                  THEN 1 ELSE 0 END;
END;
GO

-- =====================================================
-- PHAN 5: VIEW
-- =====================================================
CREATE VIEW vw_LichSuKham AS
SELECT pk.MaPK, bn.HoTen AS BenhNhan, dbo.fn_Tuoi(bn.NgaySinh) AS Tuoi,
       bs.HoTen AS BacSi, k.TenKhoa, pk.NgayKham, pk.ChanDoan, pk.TrangThai
FROM PhieuKham pk
JOIN BenhNhan bn ON pk.MaBN = bn.MaBN
JOIN BacSi bs    ON pk.MaBS = bs.MaBS
JOIN Khoa k      ON bs.MaKhoa = k.MaKhoa;
GO

CREATE VIEW vw_DoanhThuTheoKhoa AS
SELECT k.TenKhoa,
       COUNT(DISTINCT pk.MaPK) AS SoLuotKham,
       SUM(dbo.fn_TienThuoc(pk.MaPK) + dbo.fn_TienDichVu(pk.MaPK)) AS DoanhThu
FROM Khoa k
JOIN BacSi bs ON k.MaKhoa = bs.MaKhoa
JOIN PhieuKham pk ON bs.MaBS = pk.MaBS
GROUP BY k.TenKhoa;
GO

-- =====================================================
-- PHAN 6: STORED PROCEDURE
-- =====================================================
-- Them benh nhan
CREATE PROCEDURE sp_ThemBenhNhan
    @HoTen NVARCHAR(100), @GioiTinh NVARCHAR(3), @NgaySinh DATE,
    @DiaChi NVARCHAR(200), @SDT VARCHAR(15), @SoBHYT VARCHAR(20) = NULL
AS
BEGIN
    INSERT INTO BenhNhan (HoTen, GioiTinh, NgaySinh, DiaChi, SDT, SoBHYT)
    VALUES (@HoTen, @GioiTinh, @NgaySinh, @DiaChi, @SDT, @SoBHYT);
    SELECT SCOPE_IDENTITY() AS MaBN_Moi;
END;
GO

-- Lap hoa don cho phieu kham (BHYT giam 80% tien thuoc + dich vu)
CREATE PROCEDURE sp_LapHoaDon @MaPK INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM PhieuKham WHERE MaPK = @MaPK)
    BEGIN
        RAISERROR(N'Phiếu khám không tồn tại', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM HoaDon WHERE MaPK = @MaPK)
    BEGIN
        RAISERROR(N'Phiếu khám đã có hóa đơn', 16, 1);
        RETURN;
    END

    DECLARE @Tong DECIMAL(18,2) = dbo.fn_TienThuoc(@MaPK) + dbo.fn_TienDichVu(@MaPK);
    DECLARE @CoBHYT BIT = CASE WHEN EXISTS
        (SELECT 1 FROM PhieuKham pk JOIN BenhNhan bn ON pk.MaBN = bn.MaBN
         WHERE pk.MaPK = @MaPK AND bn.SoBHYT IS NOT NULL) THEN 1 ELSE 0 END;

    IF @CoBHYT = 1 SET @Tong = @Tong * 0.2;

    INSERT INTO HoaDon (MaPK, TongTien) VALUES (@MaPK, @Tong);
    UPDATE PhieuKham SET TrangThai = N'Hoàn thành' WHERE MaPK = @MaPK;
END;
GO

-- Thong ke doanh thu theo khoang ngay
CREATE PROCEDURE sp_DoanhThu @TuNgay DATE, @DenNgay DATE
AS
BEGIN
    SELECT SUM(TongTien) AS TongDoanhThu, COUNT(*) AS SoHoaDon
    FROM HoaDon
    WHERE NgayLap BETWEEN @TuNgay AND @DenNgay;
END;
GO

-- =====================================================
-- PHAN 7: TRIGGER
-- =====================================================
-- Tru ton kho khi ke don; bao loi neu khong du thuoc
CREATE TRIGGER trg_TruTonKho
ON DonThuoc
AFTER INSERT
AS
BEGIN
    -- Gop theo thuoc: 1 lan INSERT nhieu dong cung 1 thuoc van tru dung tong so luong
    IF EXISTS (SELECT 1
               FROM Thuoc t
               JOIN (SELECT MaThuoc, SUM(SoLuong) AS Tong FROM inserted GROUP BY MaThuoc) i
                 ON t.MaThuoc = i.MaThuoc
               WHERE t.SoLuongTon < i.Tong)
    BEGIN
        RAISERROR(N'Không đủ thuốc trong kho', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
    UPDATE t SET t.SoLuongTon = t.SoLuongTon - i.Tong
    FROM Thuoc t
    JOIN (SELECT MaThuoc, SUM(SoLuong) AS Tong FROM inserted GROUP BY MaThuoc) i
      ON t.MaThuoc = i.MaThuoc;
END;
GO

-- Khong cho nhap vien khi phong het giuong
CREATE TRIGGER trg_KiemTraGiuong
ON NhapVien
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM inserted i JOIN Phong p ON i.MaPhong = p.MaPhong
        WHERE (SELECT COUNT(*) FROM NhapVien nv
               WHERE nv.MaPhong = p.MaPhong AND nv.NgayRa IS NULL) > p.SoGiuong)
    BEGIN
        RAISERROR(N'Phòng đã hết giường', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- =====================================================
-- PHAN 8: INDEX
-- =====================================================
CREATE INDEX idx_PhieuKham_NgayKham ON PhieuKham(NgayKham);
CREATE INDEX idx_PhieuKham_MaBN     ON PhieuKham(MaBN);
CREATE INDEX idx_BenhNhan_HoTen     ON BenhNhan(HoTen);
GO

-- =====================================================
-- PHAN 9: TEST - LAP HOA DON VA TRUY VAN
-- =====================================================
-- Lap hoa don cho phieu kham 1..25 (phieu 26..30 van dang kham, chua co hoa don)
DECLARE @i INT = 1;
WHILE @i <= 25
BEGIN
    EXEC sp_LapHoaDon @i;
    SET @i += 1;
END
GO

-- 9.1 Danh sach benh nhan va tuoi
SELECT MaBN, HoTen, dbo.fn_Tuoi(NgaySinh) AS Tuoi, DiaChi FROM BenhNhan;

-- 9.2 Lich su kham
SELECT * FROM vw_LichSuKham ORDER BY NgayKham DESC;

-- 9.3 Doanh thu theo khoa
SELECT * FROM vw_DoanhThuTheoKhoa ORDER BY DoanhThu DESC;

-- 9.4 Benh nhan dang nam vien
SELECT bn.HoTen, p.TenPhong, nv.NgayVao, nv.LyDo
FROM NhapVien nv
JOIN BenhNhan bn ON nv.MaBN = bn.MaBN
JOIN Phong p ON nv.MaPhong = p.MaPhong
WHERE nv.NgayRa IS NULL;

-- 9.5 Thuoc duoc ke nhieu nhat
SELECT TOP 3 t.TenThuoc, SUM(dt.SoLuong) AS TongSoLuong
FROM DonThuoc dt JOIN Thuoc t ON dt.MaThuoc = t.MaThuoc
GROUP BY t.TenThuoc
ORDER BY TongSoLuong DESC;

-- 9.6 So benh nhan moi bac si da kham
SELECT bs.HoTen, COUNT(DISTINCT pk.MaBN) AS SoBenhNhan
FROM BacSi bs LEFT JOIN PhieuKham pk ON bs.MaBS = pk.MaBS
GROUP BY bs.HoTen;

-- 9.7 Thuoc sap het (ton < 250)
SELECT TenThuoc, SoLuongTon FROM Thuoc WHERE SoLuongTon < 250;

-- 9.8 Benh nhan kham tu 2 lan tro len (de minh hoa HAVING)
SELECT bn.HoTen, COUNT(*) AS SoLanKham
FROM PhieuKham pk JOIN BenhNhan bn ON pk.MaBN = bn.MaBN
GROUP BY bn.HoTen
HAVING COUNT(*) >= 2;

-- 9.9 Chi tiet hoa don
SELECT hd.MaHD, bn.HoTen, hd.NgayLap, hd.TongTien, hd.TrangThai
FROM HoaDon hd
JOIN PhieuKham pk ON hd.MaPK = pk.MaPK
JOIN BenhNhan bn ON pk.MaBN = bn.MaBN;

DECLARE @Hom DATE = CAST(GETDATE() AS DATE);
EXEC sp_DoanhThu @Hom, @Hom;   -- hoa don duoc lap trong ngay chay script
GO

-- =====================================================
-- PHAN 10: PHAN QUYEN
-- =====================================================
-- Tao 2 login: bac si (xem + them phieu kham) va le tan (them benh nhan, lap hoa don)
-- Login nam o muc server nen khong bi xoa khi DROP DATABASE -> kiem tra truoc khi tao
IF SUSER_ID('bacsi_login') IS NULL CREATE LOGIN bacsi_login WITH PASSWORD = 'BacSi@12345';
IF SUSER_ID('letan_login') IS NULL CREATE LOGIN letan_login WITH PASSWORD = 'LeTan@12345';
GO
CREATE USER bacsi_user FOR LOGIN bacsi_login;
CREATE USER letan_user FOR LOGIN letan_login;
GO
GRANT SELECT ON BenhNhan TO bacsi_user;
GRANT SELECT ON Thuoc TO bacsi_user;
GRANT SELECT ON DichVu TO bacsi_user;
GRANT SELECT ON vw_LichSuKham TO bacsi_user;
GRANT SELECT, INSERT, UPDATE ON PhieuKham TO bacsi_user;
GRANT SELECT, INSERT ON DonThuoc TO bacsi_user;
GRANT SELECT, INSERT ON ChiTietDichVu TO bacsi_user;

GRANT SELECT, INSERT, UPDATE ON BenhNhan TO letan_user;
GRANT SELECT ON PhieuKham TO letan_user;
GRANT SELECT, INSERT ON HoaDon TO letan_user;
GRANT EXECUTE ON sp_ThemBenhNhan TO letan_user;
GRANT EXECUTE ON sp_LapHoaDon TO letan_user;
DENY DELETE ON BenhNhan TO letan_user;
GO

-- =====================================================
-- PHAN 11: SAO LUU / PHUC HOI (sua duong dan cho dung may ban)
-- =====================================================
-- Bước 1: Sao lưu (tạo sẵn thư mục D:\Backup trước)
USE master;
BACKUP DATABASE QuanLyBenhVien
TO DISK = 'D:\Backup\QuanLyBenhVien.bak'
WITH INIT;
GO

-- Bước 2: Kiểm tra file sao lưu có đọc được không
RESTORE VERIFYONLY
FROM DISK = 'D:\Backup\QuanLyBenhVien.bak';
GO

-- Bước 3: Phục hồi (chỉ chạy khi thật sự muốn ghi đè database)
USE master;
ALTER DATABASE QuanLyBenhVien SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO
RESTORE DATABASE QuanLyBenhVien
FROM DISK = 'D:\Backup\QuanLyBenhVien.bak'
WITH REPLACE;
GO
ALTER DATABASE QuanLyBenhVien SET MULTI_USER;
GO
