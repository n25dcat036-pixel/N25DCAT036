-- MEAT & MEET | Phiên bản 2 file SQL | File 2/2
-- Đủ 15 truy vấn theo ba mức độ.
-- Thứ tự: 01_Setup_Database.sql -> 02_Queries.sql
-- Chạy sau các file có số thứ tự nhỏ hơn trong cùng phiên bản.
-- Chỉ chọn MỘT phiên bản. Mở mỗi file trong SSMS rồi nhấn F5.

-- 07 | Truy vấn cơ bản: câu 01 đến 05.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

-- CÂU 01. Liệt kê các gói buffet, sắp xếp theo giá người lớn tăng dần.
SELECT
    gb.MaGoi,
    gb.TenGoi,
    gb.GiaNguoiLon,
    gb.GiaTreEm,
    gb.KhungGioApDung
FROM dbo.GOI_BUFFET AS gb
ORDER BY gb.GiaNguoiLon ASC, gb.MaGoi ASC;
GO

-- CÂU 02. Liệt kê các món có giá gọi thêm lớn hơn 0.
SELECT
    ma.MaMon,
    ma.TenMon,
    ma.LoaiMon,
    ma.DonViTinh,
    ma.GiaGoiThem,
    ma.SoLuongTon
FROM dbo.MON_AN AS ma
WHERE ma.GiaGoiThem > 0
ORDER BY ma.GiaGoiThem DESC, ma.MaMon ASC;
GO

-- CÂU 03. Hiển thị danh sách bàn ăn và chi nhánh tương ứng.
SELECT
    ba.MaBan,
    ba.SoBan,
    ba.SucChua,
    ba.TrangThai,
    cn.MaCN,
    cn.TenCN
FROM dbo.BAN_AN AS ba
INNER JOIN dbo.CHI_NHANH AS cn ON cn.MaCN = ba.MaCN
ORDER BY cn.MaCN, ba.SoBan, ba.MaBan;
GO

-- CÂU 04. Hiển thị hóa đơn cùng bàn ăn và chi nhánh phát sinh.
SELECT
    hd.MaHD,
    hd.ThoiGianVao,
    hd.ThoiGianRa,
    ba.MaBan,
    ba.SoBan,
    cn.MaCN,
    cn.TenCN,
    hd.TongTien
FROM dbo.HOA_DON AS hd
INNER JOIN dbo.BAN_AN AS ba ON ba.MaBan = hd.MaBan
INNER JOIN dbo.CHI_NHANH AS cn ON cn.MaCN = ba.MaCN
ORDER BY hd.ThoiGianVao DESC, hd.MaHD;
GO

-- CÂU 05. Hiển thị hóa đơn, khách hàng và gói buffet đã chọn.
SELECT
    hd.MaHD,
    kh.MaKH,
    COALESCE(kh.HoTen, N'Khách vãng lai') AS TenKhachHang,
    gb.TenGoi,
    hd.SoNguoiLon,
    hd.SoTreEm,
    hd.TongTien,
    hd.PhuongThucTT
FROM dbo.HOA_DON AS hd
LEFT JOIN dbo.KHACH_HANG AS kh ON kh.MaKH = hd.MaKH
INNER JOIN dbo.GOI_BUFFET AS gb ON gb.MaGoi = hd.MaGoi
ORDER BY hd.MaHD;
GO

-- 08 | Truy vấn thống kê: câu 06 đến 10.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

-- CÂU 06. Đếm số hóa đơn của từng chi nhánh, kể cả chi nhánh chưa có hóa đơn.
SELECT
    cn.MaCN,
    cn.TenCN,
    COUNT(hd.MaHD) AS SoHoaDon
FROM dbo.CHI_NHANH AS cn
LEFT JOIN dbo.BAN_AN AS ba ON ba.MaCN = cn.MaCN
LEFT JOIN dbo.HOA_DON AS hd ON hd.MaBan = ba.MaBan
GROUP BY cn.MaCN, cn.TenCN
ORDER BY SoHoaDon DESC, cn.MaCN;
GO

-- CÂU 07. Tính tổng giá trị hóa đơn của các chi nhánh có tổng lớn hơn 0.
SELECT
    cn.MaCN,
    cn.TenCN,
    COUNT(hd.MaHD) AS SoHoaDon,
    SUM(CAST(hd.TongTien AS DECIMAL(18, 0))) AS TongGiaTriHoaDon
FROM dbo.CHI_NHANH AS cn
INNER JOIN dbo.BAN_AN AS ba ON ba.MaCN = cn.MaCN
INNER JOIN dbo.HOA_DON AS hd ON hd.MaBan = ba.MaBan
GROUP BY cn.MaCN, cn.TenCN
HAVING SUM(CAST(hd.TongTien AS DECIMAL(18, 0))) > 0
ORDER BY TongGiaTriHoaDon DESC, cn.MaCN;
GO

-- CÂU 08. Thống kê số lần có hóa đơn và tổng giá trị hóa đơn theo khách hàng.
SELECT
    kh.MaKH,
    kh.HoTen,
    COUNT(hd.MaHD) AS SoHoaDon,
    COALESCE(SUM(CAST(hd.TongTien AS DECIMAL(18, 0))), 0) AS TongGiaTriHoaDon
FROM dbo.KHACH_HANG AS kh
LEFT JOIN dbo.HOA_DON AS hd ON hd.MaKH = kh.MaKH
GROUP BY kh.MaKH, kh.HoTen
ORDER BY TongGiaTriHoaDon DESC, kh.MaKH;
GO

-- CÂU 09. Tìm món gọi thêm có tổng số lượng bán đạt ngưỡng tối thiểu.
DECLARE @SoLuongToiThieu INT = 2;

SELECT
    ma.MaMon,
    ma.TenMon,
    SUM(ct.SoLuong) AS TongSoLuongBan,
    SUM(CAST(ct.SoLuong AS DECIMAL(18, 0))
        * CAST(ct.DonGiaTaiThoiDiem AS DECIMAL(18, 0))) AS ThanhTienMonGoiThem
FROM dbo.MON_AN AS ma
INNER JOIN dbo.CHI_TIET_GOI_MON_THEM AS ct ON ct.MaMon = ma.MaMon
GROUP BY ma.MaMon, ma.TenMon
HAVING SUM(ct.SoLuong) >= @SoLuongToiThieu
ORDER BY TongSoLuongBan DESC, ma.MaMon;
GO

-- CÂU 10. Tính giá trị hóa đơn trung bình theo từng gói buffet đã được sử dụng.
SELECT
    gb.MaGoi,
    gb.TenGoi,
    COUNT(hd.MaHD) AS SoHoaDon,
    CAST(ROUND(AVG(CAST(hd.TongTien AS DECIMAL(19, 2))), 0)
        AS DECIMAL(18, 0)) AS GiaTriHoaDonTrungBinh
FROM dbo.GOI_BUFFET AS gb
INNER JOIN dbo.HOA_DON AS hd ON hd.MaGoi = gb.MaGoi
GROUP BY gb.MaGoi, gb.TenGoi
ORDER BY GiaTriHoaDonTrungBinh DESC, gb.MaGoi;
GO

-- 09 | Truy vấn nâng cao: câu 11 đến 15.
-- Câu 15 dùng VIEW đã được tạo trong phần thiết lập.

USE [MeatAndMeet_DB];
GO
SET NOCOUNT ON;
GO

-- CÂU 11. Tìm khách từng có ít nhất một hóa đơn đạt ngưỡng giá trị cho trước.
DECLARE @NguongHoaDon DECIMAL(19, 2) = 500000;

SELECT
    kh.MaKH,
    kh.HoTen,
    kh.SDT,
    kh.HangThe
FROM dbo.KHACH_HANG AS kh
WHERE kh.MaKH IN (
    SELECT hd.MaKH
    FROM dbo.HOA_DON AS hd
    WHERE hd.MaKH IS NOT NULL
      AND hd.TongTien >= @NguongHoaDon
)
ORDER BY kh.MaKH;
GO

-- CÂU 12. Tìm nhân viên đã lập ít nhất một hóa đơn.
SELECT
    nv.MaNV,
    nv.HoTen,
    nv.ChucVu,
    nv.MaCN
FROM dbo.NHAN_VIEN AS nv
WHERE EXISTS (
    SELECT 1
    FROM dbo.HOA_DON AS hd
    WHERE hd.MaNV = nv.MaNV
)
ORDER BY nv.MaNV;
GO

-- CÂU 13. Tìm hóa đơn có giá trị lớn hơn giá trị trung bình của mọi hóa đơn.
SELECT
    hd.MaHD,
    hd.MaKH,
    hd.MaGoi,
    hd.ThoiGianVao,
    hd.TongTien
FROM dbo.HOA_DON AS hd
WHERE hd.TongTien > (
    SELECT AVG(CAST(hd2.TongTien AS DECIMAL(19, 2)))
    FROM dbo.HOA_DON AS hd2
)
ORDER BY hd.TongTien DESC, hd.MaHD;
GO

-- CÂU 14. Tìm gói buffet chứa TẤT CẢ món thuộc một loại món cho trước.
DECLARE @LoaiMon NVARCHAR(50) = N'Hải sản';

SELECT
    gb.MaGoi,
    gb.TenGoi,
    gb.GiaNguoiLon,
    gb.GiaTreEm
FROM dbo.GOI_BUFFET AS gb
WHERE EXISTS (
    SELECT 1
    FROM dbo.MON_AN AS ma0
    WHERE ma0.LoaiMon = @LoaiMon
)
AND NOT EXISTS (
    SELECT 1
    FROM dbo.MON_AN AS ma
    WHERE ma.LoaiMon = @LoaiMon
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.CHI_TIET_GOI_BUFFET AS ctg
          WHERE ctg.MaGoi = gb.MaGoi
            AND ctg.MaMon = ma.MaMon
      )
)
ORDER BY gb.GiaNguoiLon, gb.MaGoi;
GO

-- CÂU 15. Truy vấn view tổng hợp hóa đơn.
SELECT
    MaHD,
    ThoiGianVao,
    TenCN,
    SoBan,
    TenKhachHang,
    TenGoi,
    SoNguoiLon,
    SoTreEm,
    GiamGia,
    TongTien,
    PhuongThucTT
FROM dbo.vw_TongHopHoaDon
ORDER BY ThoiGianVao DESC, MaHD;
GO
