-- =====================================================================
-- A. Truy vấn cơ bản
-- =====================================================================

-- A1. Liệt kê mã cầu thủ, họ tên, số áo, vị trí thi đấu, ngày sinh và địa chỉ của tất cả các cầu thủ.
SELECT MACT, HOTEN, SO, VITRI, NGAYSINH, DIACHI
FROM CAUTHU;

-- A2. Liệt kê thông tin các cầu thủ mang áo số 7 và thi đấu ở vị trí tiền vệ.
SELECT *
FROM CAUTHU
WHERE SO = 7 AND VITRI = 'Tiền vệ';

-- A3. Liệt kê họ tên, ngày sinh, địa chỉ và số điện thoại của tất cả các huấn luyện viên.
SELECT TENHLV, NGAYSINH, DIACHI, DIENTHOAI
FROM HUANLUYENVIEN;

-- A4. Liệt kê thông tin các cầu thủ có quốc tịch Việt Nam đang thi đấu cho câu lạc bộ Becamex Bình Dương.
SELECT CT.*
FROM CAUTHU CT
JOIN QUOCGIA  QG  ON CT.MAQG = QG.MAQG
JOIN CAULACBO CLB ON CT.MACLB = CLB.MACLB
WHERE QG.TENQG = 'Việt Nam'
	AND CLB.TENCLB = 'BECAMEX BÌNH DƯƠNG';

-- A5. Liệt kê thông tin các cầu thủ, sắp xếp theo vị trí thi đấu theo thứ tự bảng chữ cái tăng dần. Trong mỗi vị trí, sắp xếp theo ngày sinh tăng dần, từ người sinh sớm nhất đến người sinh muộn nhất.
SELECT *
FROM CAUTHU
ORDER BY VITRI ASC, NGAYSINH ASC;

-- A6. Liệt kê thông tin các cầu thủ đang thi đấu cho những câu lạc bộ có sân nhà là Long An.
SELECT CT.*
FROM CAUTHU CT
JOIN CAULACBO CLB ON CT.MACLB = CLB.MACLB
JOIN SANVD	  S   ON CLB.MASAN = S.MASAN
WHERE S.TENSAN = 'Long An';

-- A7. Liệt kê tên hai câu lạc bộ tham gia, tên sân thi đấu và kết quả của các trận đấu có kết quả hòa trong mùa bóng năm 2009.
SELECT C1.TENCLB AS CLB1, C2.TENCLB AS CLB2, S.TENSAN, TD.KETQUA
FROM TRANDAU TD
JOIN CAULACBO C1 ON TD.MACLB1 = C1.MACLB
JOIN CAULACBO C2 ON TD.MACLB2 = C2.MACLB
JOIN SANVD    S  ON TD.MASAN = S.MASAN
WHERE TD.NAM = 2009
	AND TD.KETQUA IN ('0-0', '1-1', '2-2', '3-3', '4-4', '5-5');

-- A8. Liệt kê mã huấn luyện viên, họ tên, ngày sinh, địa chỉ, vai trò và tên câu lạc bộ đang công tác của các huấn luyện viên có quốc tịch Việt Nam.
SELECT HLV.MAHLV, HLV.TENHLV, HLV.NGAYSINH, HLV.DIACHI, HC.VAITRO, CLB.TENCLB
FROM HUANLUYENVIEN HLV
JOIN QUOCGIA  QG  ON HLV.MAQG = QG.MAQG
JOIN HLV_CLB  HC  ON HLV.MAHLV = HC.MAHLV
JOIN CAULACBO CLB ON HC.MACLB = CLB.MACLB
WHERE QG.TENQG = 'Việt Nam';

-- A9.  Liệt kê tên ba câu lạc bộ đứng đầu bảng xếp hạng sau vòng 3 của mùa bóng năm 2009, theo thứ tự từ hạng 1 đến hạng 3.
SELECT CLB.TENCLB, BXH.HANG
FROM BANGXH BXH
JOIN CAULACBO CLB ON BXH.MACLB = CLB.MACLB
WHERE BXH.NAM = 2009 AND BXH.VONG = 3 AND BXH.HANG <= 3
ORDER BY BXH.HANG;

-- A10. Xác định tên câu lạc bộ và tên tỉnh nơi câu lạc bộ đó đóng quân, ứng với câu lạc bộ đứng đầu bảng xếp hạng sau vòng 3 của mùa bóng năm 2009.
SELECT CLB.TENCLB, T.TENTINH
FROM BANGXH BXH
JOIN CAULACBO CLB ON BXH.MACLB = CLB.MACLB
JOIN TINH     T   ON CLB.MATINH = T.MATINH
WHERE BXH.NAM = 2009 AND BXH.VONG = 3 AND BXH.HANG = 1;


-- =====================================================================
-- B. Các phép toán trên nhóm
-- =====================================================================

-- B1. Thống kê số lượng cầu thủ của từng câu lạc bộ.
SELECT CLB.MACLB, CLB.TENCLB, COUNT(CT.MACT) AS SO_CAU_THU
FROM CAULACBO CLB
LEFT JOIN CAUTHU CT ON CT.MACLB = CLB.MACLB
GROUP BY CLB.MACLB, CLB.TENCLB
ORDER BY SO_CAU_THU DESC;

-- B2. Thống kê số lượng cầu thủ nước ngoài (có quốc tịch khác Việt Nam) của từng câu lạc bộ.
SELECT CLB.MACLB, CLB.TENCLB, COUNT(CT.MACT) AS SO_NGOAI_BINH
FROM CAULACBO CLB
LEFT JOIN CAUTHU CT ON CT.MACLB = CLB.MACLB AND CT.MAQG <> 'VN'
GROUP BY CLB.MACLB, CLB.TENCLB
ORDER BY SO_NGOAI_BINH DESC;

-- B3. Liệt kê mã câu lạc bộ, tên câu lạc bộ, tên sân vận động, địa chỉ và số lượng cầu thủ nước ngoài của các câu lạc bộ có nhiều hơn 2 cầu thủ nước ngoài. 
SELECT CLB.MACLB, CLB.TENCLB, S.TENSAN, S.DIACHI, COUNT (*) AS SO_NGOAI_BINH
FROM CAULACBO CLB
JOIN SANVD  S 	ON CLB.MASAN = S.MASAN
JOIN CAUTHU CT 	ON CT.MACLB = CLB.MACLB
WHERE CT.MAQG <> 'VN'
GROUP BY CLB.MACLB, CLB.TENCLB, S.TENSAN, S.DIACHI
HAVING COUNT (*) > 2;

-- B4. Thống kê số lượng cầu thủ thi đấu ở vị trí tiền đạo tại các câu lạc bộ thuộc từng tỉnh. Kết quả gồm tên tỉnh và số lượng cầu thủ tương ứng
SELECT T.TENTINH, COUNT (*) AS SO_TIEN_DAO
FROM CAUTHU CT
JOIN CAULACBO CLB ON CT.MACLB = CLB.MACLB
JOIN TINH     T   ON CLB.MATINH = T.MATINH
WHERE CT.VITRI = 'Tiền đạo'
GROUP BY T.TENTINH;

-- B5. Thống kê số lượng cầu thủ theo từng quốc tịch. Kết quả gồm tên quốc gia và số lượng cầu thủ tương ứng, sắp xếp theo số lượng giảm dần.
SELECT QG.TENQG, COUNT (*) AS SO_CAU_THU
FROM CAUTHU CT
JOIN QUOCGIA QG ON CT.MAQG = QG.MAQG
GROUP BY QG.TENQG
ORDER BY SO_CAU_THU DESC;


-- =====================================================================
-- C. Các toán tử nâng cao
-- =====================================================================

-- C1. Liệt kê họ tên các huấn luyện viên đang đảm nhiệm một vai trò tại câu lạc bộ nhưng chưa có số điện thoại.
SELECT DISTINCT HLV.TENHLV
FROM HUANLUYENVIEN HLV
JOIN HLV_CLB HC ON HLV.MAHLV = HC.MAHLV
WHERE HLV.DIENTHOAI IS NULL;

-- C2. Liệt kê các huấn luyện viên có quốc tịch Việt Nam nhưng chưa từng làm công tác huấn luyện tại bất kỳ câu lạc bộ nào.
SELECT HLV.*
FROM HUANLUYENVIEN HLV
JOIN QUOCGIA QG ON HLV.MAQG = QG.MAQG
WHERE QG.TENQG = 'Việt Nam'
	AND HLV.MAHLV NOT IN (SELECT HC.MAHLV FROM HLV_CLB HC);

-- C3.  Liệt kê tên các câu lạc bộ chưa từng có cầu thủ mang quốc tịch nước ngoài thi đấu.
SELECT CLB.TENCLB
FROM CAULACBO CLB
WHERE CLB.MACLB NOT IN (SELECT CT.MACLB FROM CAUTHU CT WHERE CT.MAQG <> 'VN');

-- C4. Liệt kê danh sách các trận đấu của câu lạc bộ đang đứng đầu bảng xếp hạng sau vòng 3 của mùa bóng năm 2009. Thông tin cần hiển thị gồm ngày thi đấu, tên sân, tên hai câu lạc bộ tham gia và kết quả trận đấu.
SELECT TD.NGAYTD, S.TENSAN, C1.TENCLB AS CLB1, C2.TENCLB AS CLB2, TD.KETQUA
FROM TRANDAU TD
JOIN CAULACBO C1 ON TD.MACLB1 = C1.MACLB
JOIN CAULACBO C2 ON TD.MACLB2 = C2.MACLB
JOIN SANVD     S ON TD.MASAN = S.MASAN
WHERE (SELECT MACLB FROM BANGXH WHERE NAM = 2009 AND VONG = 3 AND HANG = 1)
	IN (TD.MACLB1, TD.MACLB2)
ORDER BY TD.NGAYTD;

-- C5.  Liệt kê thông tin các cầu thủ có quốc tịch khác Việt Nam hoặc thi đấu ở vị trí tiền đạo, nhưng không thuộc câu lạc bộ Becamex Bình Dương.
SELECT CT.*
FROM CAUTHU CT
JOIN CAULACBO CLB ON CT.MACLB = CLB.MACLB
WHERE (CT.MAQG <> 'VN' OR CT.VITRI = 'Tiền đạo')
	AND CLB.TENCLB <> 'BECAMEX BÌNH DƯƠNG';