-- =====================================================================
-- IT3090 – Database Lab 03
-- Họ tên: Nguyễn Việt Dũng – MSSV: 202416461
-- DBMS  : PostgreSQL 18 – Database: qlbongda
-- =====================================================================


-- =====================================================================
-- A. XỬ LÝ CHUỖI, NGÀY GIỜ
-- =====================================================================

-- 1. Liệt kê danh sách cầu thủ với họ tên được chuyển thành chữ in hoa. Hiển thị mã cầu thủ, họ tên và tên câu lạc bộ đang thi đấu.
SELECT CT.MACT, UPPER(CT.HOTEN) AS HOTEN, CLB.TENCLB
FROM CAUTHU AS CT
JOIN CAULACBO AS CLB ON CT.MACLB = CLB.MACLB;

-- 2. Liệt kê các cầu thủ có họ tên chứa từ "Nguyễn". Hiển thị mã cầu thủ, họ tên và vị trí thi đấu.
SELECT MACT, HOTEN, VITRI
FROM CAUTHU
WHERE HOTEN LIKE '%Nguyễn%';

-- 3. Liệt kê các trận đấu có kết quả hòa (hai đội ghi số bàn thắng bằng nhau). Hiển thị mã trận đấu, ngày thi đấu, kết quả và tên hai câu lạc bộ tham gia.
SELECT TD.MATRAN, TD.NGAYTD, TD.KETQUA, C1.TENCLB AS CLB1, C2.TENCLB AS CLB2
FROM TRANDAU AS TD
JOIN CAULACBO C1 ON TD.MACLB1 = C1.MACLB
JOIN CAULACBO C2 ON TD.MACLB2 = C2.MACLB
WHERE SUBSTRING(TD.KETQUA FROM 1 FOR POSITION ('-' IN TD.KETQUA) - 1) 
	= SUBSTRING(TD.KETQUA FROM POSITION('-' IN TD.KETQUA) + 1);

-- 4. Liệt kê các huấn luyện viên có số điện thoại được lưu trong CSDL. Hiển thị số điện thoại sau khi loại bỏ các dấu cách ( ) và dấu gạch ngang (-).
SELECT TENHLV, REPLACE(REPLACE(DIENTHOAI, ' ', ''), '-', '') AS DIENTHOAI
FROM HUANLUYENVIEN
WHERE DIENTHOAI IS NOT NULL;

-- 5. Từ cột KETQUA trong bảng TRANDAU (có định dạng ví dụ 3-1, 2-0), hãy tách thành hai cột BAN_THANG_CLB1 và BAN_THANG_CLB2, tương ứng với số bàn thắng của hai câu lạc bộ.
SELECT MATRAN, KETQUA,
		CAST(SUBSTRING(KETQUA FROM 1 FOR POSITION ('-' IN KETQUA) - 1) AS INT) AS BAN_THANG_CLB1,
		CAST(SUBSTRING(KETQUA FROM POSITION ('-' IN KETQUA) + 1) AS INT) AS BAN_THANG_CLB2
FROM TRANDAU;

-- 6. Liệt kê các cầu thủ sinh vào tháng 1 hoặc tháng 12. Hiển thị họ tên, ngày sinh và tên câu lạc bộ.
SELECT CT.HOTEN, CT.NGAYSINH, CLB.TENCLB
FROM CAUTHU AS CT
JOIN CAULACBO AS CLB ON CT.MACLB = CLB.MACLB
WHERE EXTRACT(MONTH FROM CT.NGAYSINH) IN (1, 12);

-- 7. Liệt kê các cầu thủ sinh trước ngày 01/01/2000. Hiển thị họ tên, ngày sinh và số tuổi hiện tại.
SELECT HOTEN, NGAYSINH, EXTRACT(YEAR FROM NOW()) - EXTRACT(YEAR FROM NGAYSINH) AS TUOI
FROM CAUTHU
WHERE NGAYSINH < '2000-01-01';

-- 8. Đếm số trận đấu được tổ chức trong từng tháng của năm 2026. Kết quả gồm tháng thi đấu và số lượng trận đấu tương ứng.
SELECT EXTRACT(MONTH FROM NGAYTD) AS THANG, COUNT(*) AS SO_TRAN
FROM TRANDAU
WHERE EXTRACT(YEAR FROM NGAYTD) =  2026
GROUP BY EXTRACT(MONTH FROM NGAYTD)
ORDER BY THANG;

-- 9. Liệt kê các trận đấu diễn ra trong 7 ngày gần nhất. Hiển thị mã trận đấu, ngày giờ thi đấu, tên hai câu lạc bộ tham gia và tên sân vận động.
SELECT TD.MATRAN, TD.NGAYTD, C1.TENCLB AS CLB1, C2.TENCLB AS CLB2, S.TENSAN
FROM TRANDAU  AS TD
JOIN CAULACBO AS C1 ON TD.MACLB1 = C1.MACLB
JOIN CAULACBO AS C2 ON TD.MACLB2 = C2.MACLB
JOIN SANVD	  AS S  ON TD. MASAN = S.MASAN
WHERE TD.NGAYTD >= NOW() - INTERVAL '7 days'
AND   TD.NGAYTD <= NOW();


-- =====================================================================
-- B. Truy vấn con
-- =====================================================================

-- 10. Liệt kê những cầu thủ có tuổi lớn hơn tuổi trung bình của tất cả cầu thủ trong CSDL. Hiển thị họ tên, ngày sinh và tên câu lạc bộ.
SELECT CT.HOTEN, CT.NGAYSINH, CLB.TENCLB
FROM CAUTHU AS CT
JOIN CAULACBO AS CLB ON CT.MACLB = CLB.MACLB
WHERE EXTRACT(YEAR FROM NOW()) - EXTRACT(YEAR FROM NGAYSINH) >
	  (SELECT AVG(EXTRACT(YEAR FROM NOW()) - EXTRACT(YEAR FROM NGAYSINH)) FROM CAUTHU);

-- 11. Tìm các câu lạc bộ chưa từng thi đấu trên sân nhà: Liệt kê các câu l. c bộ chưa từng xuất hiện ở vị trí MACLB1 trong bảng TRANDAU. Hiển thị mã câu lạc bộ và tên câu lạc bộ.
SELECT MACLB, TENCLB
FROM CAULACBO
WHERE MACLB NOT IN (SELECT MACLB1 FROM TRANDAU);

-- 12. Liệt kê các huấn luyện viên có vai trò là "HLV chính" tại câu lạc bộ có tên là "Becamex Bình Dương". Hiển thị tên huấn luyện viên, ngày sinh và quốc gia.
SELECT HLV.TENHLV, HLV.NGAYSINH, QG.TENQG
FROM HUANLUYENVIEN AS HLV
JOIN QUOCGIA AS QG ON HLV.MAQG = QG.MAQG
WHERE HLV.MAHLV IN (SELECT MAHLV 
					FROM HLV_CLB 
					WHERE VAITRO = 'HLV Chính'
					AND	MACLB = (SELECT MACLB FROM CAULACBO
								 WHERE TENCLB = 'BECAMEX BÌNH DƯƠNG'));

-- 13. Tìm các câu lạc bộ có điểm số cao nhất tại mỗi vòng đấu trong năm 2026. Hiển thị tên câu lạc bộ, vòng đấu, số điểm và thứ hạng.
SELECT CLB.TENCLB, BXH.VONG, BXH.DIEM, BXH.HANG
FROM BANGXH AS BXH
JOIN CAULACBO AS CLB ON BXH.MACLB = CLB.MACLB
WHERE BXH.NAM = 2026 
  AND BXH.DIEM = (SELECT MAX(BXH2.DIEM)
  				  FROM BANGXH AS BXH2
				  WHERE BXH2.NAM = BXH.NAM AND BXH2.VONG = BXH.VONG)
ORDER BY BXH.VONG;

-- 14. Liệt kê các câu lạc bộ chưa được phân công bất kỳ huấn luyện viên nào. Hiển thị mã câu lạc bộ, tên câu lạc bộ và tên tỉnh/thành phố.
SELECT CLB.MACLB, CLB.TENCLB, T.TENTINH
FROM CAULACBO AS CLB
JOIN TINH AS T ON CLB.MATINH = T.MATINH
WHERE CLB.MACLB NOT IN (SELECT MACLB FROM HLV_CLB);


-- =====================================================================
-- C. Rule
-- =====================================================================

-- 15. Khi thêm mới hoặc cập nhật thông tin cầu thủ, cần đảm bảo vị trí thi đấu (VITRI) chỉ nhận một trong các giá trị sau: Thủ môn, Tiền đạo, Tiền vệ, Trung vệ, Hậu vệ. Không chấp nhận các giá trị khác.
ALTER TABLE CAUTHU ADD CONSTRAINT CK_CAUTHU_VITRI
	CHECK (VITRI IN ('Thủ môn', 'Tiền đạo', 'Tiền vệ', 'Trung vệ', 'Hậu vệ'));

-- 16. Khi phân công huấn luyện viên cho câu lạc bộ, cần đảm bảo vai trò (VAITRO) chỉ thuộc một trong các giá trị sau: HLV chính, HLV phụ, HLV thể lực, HLV thủ môn.
ALTER TABLE HLV_CLB ADD CONSTRAINT CK_HLVCLB_VAITRO
	CHECK (VAITRO IN ('HLV Chính', 'HLV phụ', 'HLV thể lực', 'HLV thủ môn'));

-- 17. Thiết lập ràng buộc dữ liệu để đảm bảo ngày sinh (NGAYSINH) của cầu thủ phải được khai báo và cầu thủ sinh trước hoặc trong năm 2008. Không chấp nhận cầu thủ có năm sinh từ 2009 trở đi.
ALTER TABLE CAUTHU ADD CONSTRAINT CK_CAUTHU_NGAYSINH
	CHECK (NGAYSINH IS NOT NULL AND EXTRACT(YEAR FROM NGAYSINH) <= 2008);

-- 18. Thêm ràng buộc dữ liệu để đảm bảo số áo (SO) của mỗi cầu thủ phải là số nguyên dương, nằm trong khoảng từ 1 đến 99.
ALTER TABLE CAUTHU ADD CONSTRAINT CK_CAUTHU_SO
	CHECK (SO >= 1 AND SO <= 99);


-- =====================================================================
-- D. View
-- =====================================================================

-- 19. Tạo View hiển thị thông tin các cầu thủ thuộc câu lạc bộ SHB Đà Nẵng có quốc tịch Bra-xin. Thông tin cần hiển thị bao gồm: mã cầu thủ, họ tên, ngày sinh, địa chỉ và vị trí thi đấu.
CREATE VIEW V_CAUTHU_SDN_BRAXIN AS
SELECT CT.MACT, CT.HOTEN, CT.NGAYSINH, CT.DIACHI, CT.VITRI
FROM CAUTHU AS CT
JOIN CAULACBO AS CLB ON CT.MACLB = CLB.MACLB
JOIN QUOCGIA AS QG ON CT.MAQG = QG.MAQG
WHERE CLB.TENCLB = 'SHB ĐÀ NẴNG'
  AND QG.TENQG =  'Bra-xin';

SELECT * FROM V_CAUTHU_SDN_BRAXIN;

-- 20. Tạo View hiển thị thông tin các trận đấu thuộc vòng 3 của mùa bóng năm 2009. Thông tin cần hiển thị bao gồm: mã trận đấu, ngày giờ thi đấu, tên sân vận động, tên hai câu lạc bộ tham gia và kết quả trận đấu.
CREATE VIEW V_TRANDAU_VONG3_2009 AS
SELECT TD.MATRAN, TD.NGAYTD, S.TENSAN,
	   C1.TENCLB AS CLB1, C2.TENCLB AS CLB2, TD.KETQUA
FROM TRANDAU AS TD
JOIN CAULACBO AS C1 ON TD.MACLB1 = C1.MACLB
JOIN CAULACBO AS C2 ON TD.MACLB2 = C2.MACLB
JOIN SANVD AS S ON TD.MASAN = S.MASAN
WHERE TD.NAM = 2009 AND TD.VONG = 3;

-- 21. Tạo View hiển thị thông tin các huấn luyện viên có quốc tịch Việt Nam, bao gồm: mã huấn luyện viên, họ tên, ngày sinh, địa chỉ, vai trò đảm nhiệm và tên câu lạc bộ đang làm việc.
CREATE VIEW V_HLV_VN AS
SELECT HLV.MAHLV, HLV.TENHLV, HLV.NGAYSINH, HLV.DIACHI, HC.VAITRO, CLB.TENCLB
FROM HUANLUYENVIEN AS HLV
JOIN QUOCGIA AS QG ON HLV.MAQG = QG.MAQG
JOIN HLV_CLB AS HC ON HLV.MAHLV = HC.MAHLV
JOIN CAULACBO AS CLB ON HC.MACLB = CLB.MACLB
WHERE QG.TENQG = 'Việt Nam';

-- 22. Tạo View thống kê số lượng cầu thủ nước ngoài (có quốc tịch khác Việt Nam) của từng câu lạc bộ. Chỉ hiển thị những câu lạc bộ có nhiều hơn 2 cầu thủ nước ngoài. Thông tin cần hiển thị bao gồm: mã câu lạc bộ, tên câu lạc bộ, tên sân vận động, địa chỉ sân vận động và số lượng cầu thủ nước ngoài.
CREATE VIEW V_CLB_HON_2_NGOAIBINH AS
SELECT CLB.MACLB, CLB.TENCLB, S.TENSAN, S.DIACHI, COUNT(*) AS SO_NGOAI_BINH
FROM CAULACBO AS CLB
JOIN SANVD AS S ON CLB.MASAN = S.MASAN
JOIN CAUTHU AS CT ON CLB.MACLB = CT.MACLB
WHERE CT.MAQG <> 'VN'
GROUP BY CLB.MACLB, CLB.TENCLB, S.TENSAN, S.DIACHI
HAVING COUNT(*) > 2;

-- 23. Tạo View thống kê số lượng cầu thủ theo từng vị trí thi đấu của mỗi câu lạc bộ. Chỉ hiển thị những câu lạc bộ có tổng số cầu thủ lớn hơn số lượng cầu thủ trung bình của tất cả các câu lạc bộ.
CREATE VIEW V_CAUTHU_THEO_VITRI AS
SELECT CLB.MACLB, CLB.TENCLB, CT.VITRI, COUNT(*) AS SO_CAU_THU
FROM CAULACBO AS CLB
JOIN CAUTHU AS CT ON CLB.MACLB = CT.MACLB
WHERE CT.MACLB IN (
					SELECT MACLB
					FROM CAUTHU
					GROUP BY MACLB
					HAVING COUNT(*) > (SELECT 1.0 * COUNT(*) FROM CAUTHU) / (SELECT COUNT(*) FROM CAULACBO) 
					)
GROUP BY CLB.MACLB, CLB.TENCLB, CT.VITRI;

-- 24. Tạo View thống kê số lượng câu lạc bộ và số lượng cầu thủ của từng tỉnh/thành phố. Chỉ hiển thị các tỉnh/thành phố có từ 2 câu lạc bộ trở lên.
CREATE VIEW V_THONGKE_TINH AS 
SELECT T.MATINH, T.TENTINH, COUNT(DISTINCT CLB.MACLB) AS SO_CLB, COUNT(CT.MACT) AS SO_CAU_THU
FROM TINH AS T
JOIN CAULACBO AS CLB ON T.MATINH = CLB.MATINH
LEFT JOIN CAUTHU AS CT ON CLB.MACLB = CT.MACLB
GROUP BY T.MATINH, T.TENTINH
HAVING COUNT (DISTINCT CLB.MACLB) >= 2;