-- MEAT & MEET | Phiên bản 2 file SQL | File 1/2
-- Tạo CSDL, bảng, dữ liệu mẫu, trigger, thủ tục và VIEW.
-- Thứ tự: 01_Setup_Database.sql -> 02_Queries.sql
-- File này xóa và tạo lại MeatAndMeet_DB; dữ liệu hiện có sẽ mất.
-- Chỉ chọn MỘT phiên bản. Mở mỗi file trong SSMS rồi nhấn F5.

-- 01 | Khởi tạo lại cơ sở dữ liệu.
-- Xóa và tạo lại MeatAndMeet_DB; dữ liệu hiện có trong CSDL này sẽ mất.

USE master;
GO

IF DB_ID('MeatAndMeet_DB') IS NOT NULL
BEGIN
    ALTER DATABASE MeatAndMeet_DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE MeatAndMeet_DB;
END
GO

CREATE DATABASE MeatAndMeet_DB;
GO

USE MeatAndMeet_DB;
GO

-- 02 | Tạo 11 bảng và ràng buộc.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

CREATE TABLE CHI_NHANH (
    MaCN VARCHAR(10) PRIMARY KEY,
    TenCN NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(200) NOT NULL,
    SDT VARCHAR(15) NOT NULL UNIQUE,
    GioMoCua NVARCHAR(50) NOT NULL
);

CREATE TABLE BAN_AN (
    MaBan VARCHAR(10) PRIMARY KEY,
    MaCN VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES CHI_NHANH(MaCN),
    SoBan VARCHAR(10) NOT NULL,
    SucChua INT NOT NULL CHECK (SucChua > 0),
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Trống'
        CHECK (TrangThai IN (N'Trống', N'Đang dùng', N'Đã đặt')),
    CONSTRAINT UQ_BanAn_ChiNhanh UNIQUE (MaCN, SoBan)
);

CREATE TABLE NHAN_VIEN (
    MaNV VARCHAR(10) PRIMARY KEY,
    MaCN VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES CHI_NHANH(MaCN),
    HoTen NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10) NOT NULL CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác')),
    NgaySinh DATE NOT NULL,
    SDT VARCHAR(15) NOT NULL UNIQUE,
    ChucVu NVARCHAR(50) NOT NULL,
    LuongCoBan DECIMAL(12, 0) NOT NULL CHECK (LuongCoBan >= 0),
    MaQuanLy VARCHAR(10) NULL FOREIGN KEY REFERENCES NHAN_VIEN(MaNV)
);

CREATE TABLE KHACH_HANG (
    MaKH VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    SDT VARCHAR(15) NOT NULL UNIQUE,
    Email VARCHAR(100) UNIQUE,
    HangThe NVARCHAR(20) NOT NULL DEFAULT N'Thường'
        CHECK (HangThe IN (N'Thường', N'Bạc', N'Vàng')),
    DiemTichLuy INT NOT NULL DEFAULT 0 CHECK (DiemTichLuy >= 0)
);

CREATE TABLE DAT_BAN (
    MaDatBan VARCHAR(10) PRIMARY KEY,
    MaKH VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES KHACH_HANG(MaKH),
    MaBan VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES BAN_AN(MaBan),
    ThoiGianDen DATETIME NOT NULL,
    SoLuongKhach INT NOT NULL CHECK (SoLuongKhach > 0),
    TrangThaiDat NVARCHAR(20) NOT NULL DEFAULT N'Chờ'
        CHECK (TrangThaiDat IN (N'Chờ', N'Đã nhận bàn', N'Hủy')),
    GhiChu NVARCHAR(255) NULL
);

CREATE TABLE GOI_BUFFET (
    MaGoi VARCHAR(10) PRIMARY KEY,
    TenGoi NVARCHAR(100) NOT NULL,
    GiaNguoiLon DECIMAL(12, 0) NOT NULL CHECK (GiaNguoiLon > 0),
    GiaTreEm DECIMAL(12, 0) NOT NULL CHECK (GiaTreEm >= 0),
    KhungGioApDung NVARCHAR(100) NOT NULL
);

CREATE TABLE MON_AN (
    MaMon VARCHAR(10) PRIMARY KEY,
    TenMon NVARCHAR(100) NOT NULL,
    LoaiMon NVARCHAR(30) NOT NULL
        CHECK (LoaiMon IN (N'Thịt nướng', N'Hải sản', N'Lẩu', N'Đồ uống', N'Món thêm')),
    DonViTinh NVARCHAR(20) NOT NULL,
    GiaGoiThem DECIMAL(12, 0) NOT NULL DEFAULT 0 CHECK (GiaGoiThem >= 0),
    SoLuongTon INT NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0)
);

CREATE TABLE CHI_TIET_GOI_BUFFET (
    MaGoi VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES GOI_BUFFET(MaGoi),
    MaMon VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES MON_AN(MaMon),
    PRIMARY KEY (MaGoi, MaMon)
);

CREATE TABLE KHUYEN_MAI (
    MaKM VARCHAR(10) PRIMARY KEY,
    TenKM NVARCHAR(100) NOT NULL,
    PhanTramGiam INT NOT NULL CHECK (PhanTramGiam BETWEEN 0 AND 100),
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    DieuKienToiThieu DECIMAL(12, 0) NOT NULL DEFAULT 0 CHECK (DieuKienToiThieu >= 0),
    CONSTRAINT CHK_NgayKM CHECK (NgayKetThuc >= NgayBatDau)
);

CREATE TABLE HOA_DON (
    MaHD VARCHAR(10) PRIMARY KEY,
    MaBan VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES BAN_AN(MaBan),
    MaNV VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES NHAN_VIEN(MaNV),
    MaKH VARCHAR(10) NULL FOREIGN KEY REFERENCES KHACH_HANG(MaKH),
    MaGoi VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES GOI_BUFFET(MaGoi),
    MaKM VARCHAR(10) NULL FOREIGN KEY REFERENCES KHUYEN_MAI(MaKM),
    ThoiGianVao DATETIME NOT NULL DEFAULT GETDATE(),
    ThoiGianRa DATETIME NULL,
    SoNguoiLon INT NOT NULL CHECK (SoNguoiLon >= 0),
    SoTreEm INT NOT NULL DEFAULT 0 CHECK (SoTreEm >= 0),
    GiamGia DECIMAL(12, 0) NOT NULL DEFAULT 0 CHECK (GiamGia >= 0),
    TongTien DECIMAL(12, 0) NOT NULL DEFAULT 0 CHECK (TongTien >= 0),
    PhuongThucTT NVARCHAR(30) NULL
        CHECK (PhuongThucTT IN (N'Tiền mặt', N'Chuyển khoản', N'Thẻ', N'Ví điện tử')),
    CONSTRAINT CHK_ThoiGianHD CHECK (ThoiGianRa IS NULL OR ThoiGianRa >= ThoiGianVao)
);

CREATE TABLE CHI_TIET_GOI_MON_THEM (
    MaHD VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES HOA_DON(MaHD),
    MaMon VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES MON_AN(MaMon),
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGiaTaiThoiDiem DECIMAL(12, 0) NOT NULL CHECK (DonGiaTaiThoiDiem >= 0),
    PRIMARY KEY (MaHD, MaMon)
);
GO

-- 03 | Thêm dữ liệu mẫu.
-- HD005 = 1078600; HD008 = 1339600, theo công thức tổng tiền.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

INSERT INTO CHI_NHANH (MaCN, TenCN, DiaChi, SDT, GioMoCua) VALUES
('CN01', N'Meat & Meet Lê Thị Riêng', N'8 Lê Thị Riêng, Quận 1, TP.HCM', '02839251001', N'10:00 - 22:00'),
('CN02', N'Meat & Meet Estella Place', N'88 Song Hành, TP. Thủ Đức, TP.HCM', '02839251002', N'10:00 - 22:00'),
('CN03', N'Meat & Meet Saigon Centre', N'65 Lê Lợi, Quận 1, TP.HCM', '02839251003', N'10:00 - 22:00'),
('CN04', N'Meat & Meet Vạn Hạnh Mall', N'11 Sư Vạn Hạnh, Quận 10, TP.HCM', '02839251004', N'10:00 - 22:00'),
('CN05', N'Meat & Meet Gigamall', N'240 Phạm Văn Đồng, TP. Thủ Đức, TP.HCM', '02839251005', N'10:00 - 22:00');

INSERT INTO BAN_AN (MaBan, MaCN, SoBan, SucChua, TrangThai) VALUES
('B01', 'CN01', '01', 4, N'Trống'),
('B02', 'CN01', '02', 4, N'Trống'),
('B05', 'CN01', '05', 6, N'Trống'),
('B06', 'CN01', '06', 8, N'Đã đặt'),
('B11', 'CN02', '11', 4, N'Trống'),
('B12', 'CN02', '12', 4, N'Đang dùng'),
('B13', 'CN02', '13', 6, N'Trống'),
('B21', 'CN03', '21', 4, N'Trống'),
('B22', 'CN03', '22', 6, N'Đã đặt'),
('B31', 'CN04', '31', 4, N'Trống'),
('B32', 'CN04', '32', 8, N'Trống'),
('B41', 'CN05', '41', 6, N'Trống');

INSERT INTO NHAN_VIEN (MaNV, MaCN, HoTen, GioiTinh, NgaySinh, SDT, ChucVu, LuongCoBan, MaQuanLy) VALUES
('NV01', 'CN01', N'Trần Minh Quân', N'Nam', '1992-04-12', '0901000001', N'Quản lý chi nhánh', 18000000, NULL),
('NV02', 'CN01', N'Lê Thị Hồng Nhung', N'Nữ', '1999-08-20', '0901000002', N'Thu ngân', 9500000, 'NV01'),
('NV03', 'CN01', N'Phạm Quốc Bảo', N'Nam', '2001-02-15', '0901000003', N'Phục vụ', 7500000, 'NV01'),
('NV04', 'CN02', N'Nguyễn Hoàng Anh', N'Nam', '1993-11-05', '0901000004', N'Quản lý chi nhánh', 18000000, NULL),
('NV05', 'CN02', N'Võ Ngọc Hân', N'Nữ', '2000-06-10', '0901000005', N'Thu ngân', 9500000, 'NV04'),
('NV06', 'CN02', N'Đặng Thành Đạt', N'Nam', '2002-01-25', '0901000006', N'Phục vụ', 7500000, 'NV04'),
('NV07', 'CN03', N'Bùi Thanh Tùng', N'Nam', '1994-07-18', '0901000007', N'Quản lý chi nhánh', 17500000, NULL),
('NV08', 'CN03', N'Đỗ Mỹ Linh', N'Nữ', '2001-09-30', '0901000008', N'Thu ngân', 9000000, 'NV07'),
('NV09', 'CN04', N'Huỳnh Tấn Phát', N'Nam', '1995-03-14', '0901000009', N'Quản lý chi nhánh', 17500000, NULL),
('NV10', 'CN04', N'Ngô Bảo Châu', N'Nữ', '2002-12-01', '0901000010', N'Thu ngân', 9000000, 'NV09');

INSERT INTO KHACH_HANG (MaKH, HoTen, SDT, Email, HangThe, DiemTichLuy) VALUES
('KH01', N'Hồ Nam Thịnh', '0912000001', 'thinh.hn@gmail.com', N'Vàng', 1500),
('KH02', N'Nguyễn Đức Tâm', '0912000002', 'tam.nd@gmail.com', N'Bạc', 820),
('KH03', N'Trương Thanh Phương', '0912000003', 'phuong.tt@gmail.com', N'Bạc', 650),
('KH04', N'Hồ Đức Trí', '0912000004', 'tri.hd@gmail.com', N'Thường', 210),
('KH05', N'Thạch Chanh Sê Rây', '0912000005', 'seray.tc@gmail.com', N'Vàng', 1800),
('KH06', N'Lê Gia Huy', '0912000006', 'huy.lg@gmail.com', N'Thường', 150),
('KH07', N'Phạm Thảo Vy', '0912000007', 'vy.pt@gmail.com', N'Bạc', 540),
('KH08', N'Trần Quốc Khánh', '0912000008', 'khanh.tq@gmail.com', N'Vàng', 2100),
('KH09', N'Nguyễn Minh Thư', '0912000009', 'thu.nm@gmail.com', N'Thường', 90),
('KH10', N'Vũ Hoàng Long', '0912000010', 'long.vh@gmail.com', N'Thường', 300);

INSERT INTO GOI_BUFFET (MaGoi, TenGoi, GiaNguoiLon, GiaTreEm, KhungGioApDung) VALUES
('GOI01', N'Buffet Nướng 199K', 199000, 99000, N'Thứ 2 - Thứ 6 (10:00 - 16:00)'),
('GOI02', N'Buffet Nướng & Lẩu 269K', 269000, 129000, N'Cả tuần (10:00 - 22:00)'),
('GOI03', N'Buffet Cao Cấp 319K', 319000, 159000, N'Cả tuần (10:00 - 22:00)'),
('GOI04', N'Buffet Hải Sản Đặc Biệt 369K', 369000, 179000, N'Cuối tuần & Ngày lễ');

INSERT INTO MON_AN (MaMon, TenMon, LoaiMon, DonViTinh, GiaGoiThem, SoLuongTon) VALUES
('M01', N'Pepsi Lon', N'Đồ uống', N'Lon', 25000, 120),
('M02', N'Rượu Soju Nho', N'Đồ uống', N'Chai', 85000, 60),
('M03', N'Bia Tiger Crystal', N'Đồ uống', N'Lon', 35000, 100),
('M04', N'Nước Suối Aquafina', N'Đồ uống', N'Chai', 15000, 150),
('M05', N'Phô Mai Kéo Sợi', N'Món thêm', N'Phần', 45000, 40),
('M06', N'Ba Chỉ Bò Mỹ', N'Thịt nướng', N'Đĩa', 0, 200),
('M07', N'Nạc Vai Heo Sốt Cay', N'Thịt nướng', N'Đĩa', 0, 200),
('M08', N'Tôm Sú Nướng Muối Ớt', N'Hải sản', N'Đĩa', 0, 150),
('M09', N'Bạch Tuộc Sốt Hàn Quốc', N'Hải sản', N'Đĩa', 0, 150),
('M10', N'Lẩu Kim Chi Hải Sản', N'Lẩu', N'Nồi', 0, 100),
('M11', N'Lẩu Bulgogi Bò', N'Lẩu', N'Nồi', 0, 100),
('M12', N'Sườn Bò Los Angeles', N'Thịt nướng', N'Đĩa', 95000, 50);

INSERT INTO CHI_TIET_GOI_BUFFET (MaGoi, MaMon) VALUES
('GOI01', 'M06'), ('GOI01', 'M07'),
('GOI02', 'M06'), ('GOI02', 'M07'), ('GOI02', 'M10'), ('GOI02', 'M11'),
('GOI03', 'M06'), ('GOI03', 'M07'), ('GOI03', 'M08'), ('GOI03', 'M09'), ('GOI03', 'M10'), ('GOI03', 'M11'),
('GOI04', 'M06'), ('GOI04', 'M07'), ('GOI04', 'M08'), ('GOI04', 'M09'), ('GOI04', 'M10'), ('GOI04', 'M11'), ('GOI04', 'M12');

INSERT INTO KHUYEN_MAI (MaKM, TenKM, PhanTramGiam, NgayBatDau, NgayKetThuc, DieuKienToiThieu) VALUES
('KM01', N'Ưu đãi Thành viên Vàng 10%', 10, '2026-01-01', '2026-12-31', 500000),
('KM02', N'Mừng ngày Nhà giáo 20/11', 15, '2026-11-15', '2026-11-25', 800000),
('KM03', N'Giảm giá nhóm từ 4 người', 5, '2026-10-01', '2026-12-31', 1000000),
('KM04', N'Happy Hour Trưa thứ 3', 10, '2026-11-01', '2026-11-30', 300000);

INSERT INTO DAT_BAN (MaDatBan, MaKH, MaBan, ThoiGianDen, SoLuongKhach, TrangThaiDat, GhiChu) VALUES
('DB01', 'KH01', 'B05', '2026-11-18 18:30:00', 5, N'Đã nhận bàn', N'Ngồi gần cửa sổ'),
('DB02', 'KH02', 'B12', '2026-11-19 19:00:00', 2, N'Đã nhận bàn', N'Khách dị ứng hải sản'),
('DB03', 'KH03', 'B06', '2026-11-21 18:00:00', 6, N'Chờ', N'Tiệc sinh nhật'),
('DB04', 'KH04', 'B22', '2026-11-21 19:30:00', 4, N'Chờ', NULL),
('DB05', 'KH05', 'B01', '2026-11-17 12:00:00', 4, N'Đã nhận bàn', NULL),
('DB06', 'KH06', 'B11', '2026-11-17 18:30:00', 3, N'Hủy', N'Khách báo bận đột xuất'),
('DB07', 'KH07', 'B21', '2026-11-18 19:00:00', 4, N'Đã nhận bàn', NULL),
('DB08', 'KH08', 'B31', '2026-11-19 12:30:00', 4, N'Đã nhận bàn', N'Cần ghế trẻ em'),
('DB09', 'KH09', 'B32', '2026-11-19 18:00:00', 6, N'Đã nhận bàn', NULL),
('DB10', 'KH10', 'B41', '2026-11-20 19:00:00', 5, N'Chờ', NULL);

INSERT INTO HOA_DON (MaHD, MaBan, MaNV, MaKH, MaGoi, MaKM, ThoiGianVao, ThoiGianRa, SoNguoiLon, SoTreEm, GiamGia, TongTien, PhuongThucTT) VALUES
('HD001', 'B05', 'NV02', 'KH01', 'GOI02', NULL,   '2026-11-18 18:30:00', '2026-11-18 20:45:00', 5, 0, 0,      1640000, N'Chuyển khoản'),
('HD002', 'B12', 'NV05', 'KH02', 'GOI01', NULL,   '2026-11-19 19:00:00', NULL,                  2, 0, 0,       398000, NULL),
('HD003', 'B01', 'NV02', 'KH05', 'GOI03', 'KM01', '2026-11-17 12:00:00', '2026-11-17 14:00:00', 4, 0, 127600, 1273400, N'Thẻ'),
('HD004', 'B21', 'NV08', 'KH07', 'GOI02', NULL,   '2026-11-18 19:00:00', '2026-11-18 21:00:00', 4, 0, 0,      1146000, N'Ví điện tử'),
('HD005', 'B31', 'NV10', 'KH08', 'GOI03', 'KM02', '2026-11-19 12:30:00', '2026-11-19 14:30:00', 3, 1, 167400, 1078600, N'Chuyển khoản'),
('HD006', 'B32', 'NV10', 'KH09', 'GOI02', 'KM03', '2026-11-19 18:00:00', '2026-11-19 20:15:00', 6, 0, 80700,  1723300, N'Tiền mặt'),
('HD007', 'B02', 'NV02', 'KH03', 'GOI01', NULL,   '2026-11-15 11:30:00', '2026-11-15 13:15:00', 3, 0, 0,       647000, N'Ví điện tử'),
('HD008', 'B13', 'NV05', 'KH04', 'GOI04', 'KM02', '2026-11-16 18:00:00', '2026-11-16 20:30:00', 4, 0, 221400, 1339600, N'Thẻ'),
('HD009', 'B41', 'NV05', NULL,   'GOI02', NULL,   '2026-11-16 19:00:00', '2026-11-16 21:00:00', 2, 0, 0,       588000, N'Tiền mặt'),
('HD010', 'B01', 'NV02', 'KH01', 'GOI03', 'KM01', '2026-11-19 18:00:00', '2026-11-19 20:00:00', 2, 0, 63800,   659200, N'Chuyển khoản');

INSERT INTO CHI_TIET_GOI_MON_THEM (MaHD, MaMon, SoLuong, DonGiaTaiThoiDiem) VALUES
('HD001', 'M01', 5, 25000),
('HD001', 'M02', 2, 85000),
('HD003', 'M01', 2, 25000),
('HD003', 'M05', 1, 45000),
('HD003', 'M04', 2, 15000),
('HD004', 'M03', 2, 35000),
('HD005', 'M02', 1, 85000),
('HD005', 'M05', 1, 45000),
('HD006', 'M01', 4, 25000),
('HD006', 'M05', 2, 45000),
('HD007', 'M01', 2, 25000),
('HD008', 'M02', 1, 85000),
('HD009', 'M01', 2, 25000),
('HD010', 'M02', 1, 85000);
GO

-- 04 | Tạo hai trigger nghiệp vụ.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

-- TRIGGER 1: Tự động trừ tồn kho trong bảng MON_AN khi gọi thêm món
CREATE TRIGGER trg_TruTonKho_MonAn
ON CHI_TIET_GOI_MON_THEM
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Kiểm tra xem món gọi thêm có đủ tồn kho không
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN MON_AN m ON i.MaMon = m.MaMon
        WHERE m.SoLuongTon < i.SoLuong
    )
    BEGIN
        RAISERROR(N'Lỗi: Số lượng tồn kho của món không đủ để phục vụ!', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Trừ số lượng tồn kho
    UPDATE m
    SET m.SoLuongTon = m.SoLuongTon - i.SoLuong
    FROM MON_AN m
    JOIN inserted i ON m.MaMon = i.MaMon;
END;
GO

-- TRIGGER 2: Tự động tính lại Tổng tiền hóa đơn khi thêm/sửa/xóa món gọi thêm
CREATE TRIGGER trg_CapNhatTongTien_HD
ON CHI_TIET_GOI_MON_THEM
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH AffectedHD AS (
        SELECT MaHD FROM inserted
        UNION
        SELECT MaHD FROM deleted
    )
    UPDATE hd
    SET TongTien =
        (hd.SoNguoiLon * g.GiaNguoiLon + hd.SoTreEm * g.GiaTreEm)
        + ISNULL((
            SELECT SUM(ct.SoLuong * ct.DonGiaTaiThoiDiem)
            FROM CHI_TIET_GOI_MON_THEM ct
            WHERE ct.MaHD = hd.MaHD
        ), 0)
        - hd.GiamGia
    FROM HOA_DON hd
    JOIN GOI_BUFFET g ON hd.MaGoi = g.MaGoi
    JOIN AffectedHD a ON hd.MaHD = a.MaHD;
END;
GO

-- 05 | Tạo hai thủ tục lưu trữ.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

-- PROCEDURE 1: Thống kê doanh thu theo từng chi nhánh trong khoảng thời gian
CREATE PROCEDURE sp_ThongKeDoanhThu_ChiNhanh
    @TuNgay DATETIME,
    @DenNgay DATETIME
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        cn.MaCN,
        cn.TenCN,
        COUNT(hd.MaHD) AS SoHoaDon,
        SUM(hd.SoNguoiLon + hd.SoTreEm) AS TongLuotKhach,
        ISNULL(SUM(hd.TongTien), 0) AS TongDoanhThu
    FROM CHI_NHANH cn
    LEFT JOIN BAN_AN b ON cn.MaCN = b.MaCN
    LEFT JOIN HOA_DON hd ON b.MaBan = hd.MaBan
        AND hd.ThoiGianVao BETWEEN @TuNgay AND @DenNgay
        AND hd.ThoiGianRa IS NOT NULL -- Chỉ tính hóa đơn đã thanh toán
    GROUP BY cn.MaCN, cn.TenCN
    ORDER BY TongDoanhThu DESC;
END;
GO

-- PROCEDURE 2: Kiểm tra danh sách bàn trống theo chi nhánh và khung giờ mong muốn
CREATE PROCEDURE sp_KiemTraBanTrong
    @MaCN VARCHAR(10),
    @ThoiGianCanDat DATETIME,
    @SoKhach INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        b.MaBan,
        b.SoBan,
        b.SucChua,
        b.TrangThai
    FROM BAN_AN b
    WHERE b.MaCN = @MaCN
      AND b.SucChua >= @SoKhach
      AND b.TrangThai <> N'Đang dùng'
      AND b.MaBan NOT IN (
          SELECT db.MaBan
          FROM DAT_BAN db
          WHERE db.TrangThaiDat = N'Chờ'
            -- Tránh trùng lịch đặt trong khoảng +- 2 tiếng
            AND ABS(DATEDIFF(MINUTE, db.ThoiGianDen, @ThoiGianCanDat)) < 120
      )
    ORDER BY b.SucChua ASC;
END;
GO

-- 06 | Tạo view tổng hợp hóa đơn.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER VIEW dbo.vw_TongHopHoaDon
AS
SELECT
    hd.MaHD,
    hd.ThoiGianVao,
    hd.ThoiGianRa,
    cn.MaCN,
    cn.TenCN,
    ba.MaBan,
    ba.SoBan,
    kh.MaKH,
    COALESCE(kh.HoTen, N'Khách vãng lai') AS TenKhachHang,
    gb.MaGoi,
    gb.TenGoi,
    hd.SoNguoiLon,
    hd.SoTreEm,
    hd.GiamGia,
    hd.TongTien,
    hd.PhuongThucTT
FROM dbo.HOA_DON AS hd
INNER JOIN dbo.BAN_AN AS ba ON ba.MaBan = hd.MaBan
INNER JOIN dbo.CHI_NHANH AS cn ON cn.MaCN = ba.MaCN
LEFT JOIN dbo.KHACH_HANG AS kh ON kh.MaKH = hd.MaKH
INNER JOIN dbo.GOI_BUFFET AS gb ON gb.MaGoi = hd.MaGoi;
GO
