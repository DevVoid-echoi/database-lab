-- =====================================================================
-- IT3090 – Database Lab 04 – Stored Procedure & Trigger
-- Họ tên: Nguyễn Việt Dũng – MSSV: 202416461
-- DBMS  : PostgreSQL 18 – Database: qlbongda
-- =====================================================================

-- =====================================================================
-- A. Stored Procedure
-- =====================================================================
-- 1. In ra dòng ‘Xin chào’.
CREATE PROCEDURE usp_XinChao()
LANGUAGE plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Xin chào';
END;
$$;

CALL usp_XinChao();

-- 2. In ra dòng ‘Xin chào’ + @ten với @ten là tham số đầu vào là tên của bạn. Cho thực thi và in giá trị của các tham số này để kiểm tra.
CREATE PROCEDURE usp_XinChaoTen(p_ten VARCHAR)
language plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Xin chào %', p_ten;
END;
$$;

CALL usp_XinChaoTen('Nguyễn Việt Dũng');

-- 3. Nhập vào 2 số @s1, @s2. In ra câu ‘tổng là : @tg ‘ với @tg =@s1+@s2.
CREATE PROCEDURE usp_InTong(p_s1 INT, p_s2 INT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_tg INT;
BEGIN
	v_tg := p_s1 + p_s2;
	RAISE NOTICE 'Tổng là : %', v_tg;
END;
$$;

CALL usp_InTong(3,5);

-- 4_1. Nhập vào 2 số @s1,@s2. Xuất tổng @s1+@s2 ra tham số @tong. 
CREATE PROCEDURE usp_TongOut(p_s1 INT, p_s2 INT, OUT p_tong INT)
LANGUAGE plpgsql
AS $$
BEGIN
	p_tong := p_s1 + p_s2;
END;
$$;

CALL usp_TongOut(3, 5, NULL);

-- 4_2. Nhập vào 2 số @s1,@s2. In ra câu ‘Số lớn nhất của @s1 và @s2 là max’ với @s1,@s2,max là các giá trị tương ứng.
CREATE PROCEDURE usp_InMax(p_s1 INT, p_s2 INT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_max INT;
BEGIN
	IF p_s1 > p_s2 THEN
		v_max := p_s1;
	ELSE
		v_max := p_s2;
	END IF;
	RAISE NOTICE 'Số lớn nhất của % và % là %', p_s1, p_s2, v_max;
END;
$$;

CALL usp_InMax(9, 11);

-- 5. Nhập vào 2 số @s1,@s2. Xuất min và max của chúng ra tham số @min và @max. Cho thực thi và in giá trị của các tham số này để kiểm tra.
CREATE PROCEDURE usp_MinMax(p_s1 INT, p_s2 INT, OUT p_min INT, OUT p_max INT)
LANGUAGE plpgsql
AS $$
BEGIN
	IF p_s1 > p_s2 THEN
		p_min := p_s2;
		p_max := p_s1;
	ELSE
		p_min := p_s1;
		p_max := p_s2;
	END IF;
END;
$$;

CALL usp_MinMax(11, 9, NULL, NULL);

-- 7. Nhập vào số nguyên @n. In ra tổng các số chẵn từ 1 đến @n
CREATE PROCEDURE usp_TongChan(p_n INT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_i		INT := 1;
	v_tong	INT := 0;
BEGIN
	WHILE v_i <= p_n LOOP
		IF v_i % 2 = 0 THEN
			v_tong := v_tong + v_i;
		END IF;
		v_i := v_i + 1;
	END LOOP;
	RAISE NOTICE 'Tổng các số chẵn từ 1 đến % là %', p_n, v_tong;
END;
$$;

CALL usp_TongChan(15);

-- 8. Nhập vào số nguyên @n. In ra tổng và số lượng các số chẵn từ 1 đến @n Cho thực thi và in giá trị của các tham số này để kiểm tra.
CREATE PROCEDURE usp_TongVaSoLuongChan(p_n INT, OUT v_tong INT, OUT v_soluong INT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_i			INT := 1;
BEGIN
	v_tong := 0;
	v_soluong := 0;
	WHILE v_i <= p_n LOOP
		if v_i % 2 = 0 THEN
			v_tong := v_tong + v_i;
			v_soluong := v_soluong + 1;
		END IF;
		v_i := v_i + 1;
	END LOOP;
END;
$$;

CALL usp_TongVaSoLuongChan(20, NULL, NULL);

-- 9. Viết store procedure để tìm kiếm cầu thủ theo tên Input: Họ và Tên (có thể viết hoa hay viết thường đều được) Output: Các cầu thủ có tên đó
CREATE FUNCTION usp_TimCauThuTheoTen(p_hoten VARCHAR)
RETURNS SETOF CAUTHU
LANGUAGE sql
AS $$
	SELECT *
	FROM CAUTHU
	WHERE LOWER(HOTEN COLLATE "und-x-icu")
		LIKE CONCAT('%', LOWER(p_hoten COLLATE "und-x-icu"), '%');
$$;

SELECT * FROM usp_TimCauThuTheoTen('Nguyễn Vũ Phong');
SELECT * FROM usp_TimCauThuTheoTen('rOnAlDo');

-- 10. 4 thủ tục Insert / Update / Delete / Select cho bảng CAUTHU.
CREATE PROCEDURE usp_InsertCauThu(p_mact INT, p_hoten VARCHAR, p_vitri VARCHAR,
								  p_ngaysinh TIMESTAMP, p_diachi VARCHAR, p_maclb VARCHAR, 
								  p_maqg VARCHAR, p_so INT)
LANGUAGE plpgsql
AS $$
BEGIN
	INSERT INTO CAUTHU (MACT, HOTEN, VITRI, NGAYSINH, DIACHI, MACLB, MAQG, SO)
	VALUES (p_mact, p_hoten, p_vitri, p_ngaysinh, p_diachi, p_maclb, p_maqg, p_so);
END;
$$;

CREATE PROCEDURE usp_UpdateCauThu(p_mact INT, p_hoten VARCHAR, p_vitri VARCHAR,
								  p_ngaysinh TIMESTAMP, p_diachi VARCHAR, p_maclb VARCHAR, 
								  p_maqg VARCHAR, p_so INT)
LANGUAGE plpgsql
AS $$
BEGIN
	UPDATE CAUTHU
	SET HOTEN = p_hoten, VITRI = p_vitri, NGAYSINH = p_ngaysinh, DIACHI = p_diachi,
		MACLB = p_maclb, MAQG = p_maqg, SO = p_so
	WHERE MACT = p_mact;
END;
$$;

CREATE PROCEDURE usp_DeleteCauThu(p_mact INT)
LANGUAGE plpgsql
AS $$
BEGIN
	DELETE FROM CAUTHU WHERE MACT = p_mact;
END;
$$;

CREATE FUNCTION usp_SelectCauThu()
RETURNS SETOF CAUTHU
LANGUAGE sql
AS $$
	SELECT * FROM CAUTHU;
$$;

CALL usp_InsertCauThu(100, 'Lê Văn Thử', 'Hậu vệ', '2000-05-10', NULL, 'GDT', 'VN', 5);
CALL usp_UpdateCauThu(100, 'Lê Văn Thử', 'Trung vệ', '2000-05-10', 'Long An', 'GDT', 'VN', 6);
SELECT * FROM usp_SelectCauThu();
CALL usp_DeleteCauThu(100);

-- =====================================================================
-- B. Trigger
-- =====================================================================
-- 1. Khi thêm cầu thủ mới, kiểm tra vị trí trên sân của cần thủ chỉ thuộc một trong các vị trí sau: Thủ môn, Tiền đạo, Tiền vệ, Trung vệ, Hậu vệ.
CREATE FUNCTION fn_KiemTraViTri()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF NEW.VITRI NOT IN ('Thủ môn', 'Tiền đạo', 'Tiền vệ', 'Trung vệ', 'Hậu vệ') THEN
		RAISE EXCEPTION 'Vị trí % không hợp lệ', NEW.VITRI;
	END IF;
	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_KiemTraViTri
	BEFORE INSERT ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_KiemTraVitri();

-- 2. Khi thêm cầu thủ mới, kiểm tra số áo của cầu thủ thuộc cùng một câu lạc bộ phải khác nhau.
CREATE FUNCTION fn_KiemTraSoAo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF EXISTS (SELECT 1 FROM CAUTHU
				WHERE MACLB = NEW.MACLB AND SO = NEW.SO) THEN
		RAISE EXCEPTION 'Số áo % đã có người mặc ở CLB %', NEW.SO, NEW.MACLB;
	END IF;
	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_KiemTraSoAo
	BEFORE INSERT ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_KiemTraSoAo();

-- 3. Khi thêm thông tin cầu thủ thì in ra câu thông báo bằng Tiếng Việt ‘Đã thêm cầu thủ mới’.
CREATE FUNCTION fn_ThongBaoThemCauThu()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Đã thêm cầu thủ mới';
	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_ThongBaoThemCauThu
	AFTER INSERT ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_ThongBaoThemCauThu();

-- 4. Khi thêm cầu thủ mới, kiểm tra số lượng cầu thủ nước ngoài ở mỗi câu lạc bộ chỉ được phép đăng ký tối đa 8 cầu thủ.
CREATE FUNCTION fn_KiemTraNgoaiBinh()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF NEW.MAQG <> 'VN'
		AND (SELECT COUNT(*) FROM CAUTHU
			 WHERE MACLB = NEW.MACLB AND MAQG <> 'VN') >= 8 THEN
		RAISE EXCEPTION 'CLB % đã có 8 cầu thủ nước ngoài', NEW.MACLB;
	END IF;
	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_KiemTraNgoaiBinh
	BEFORE INSERT ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_KiemTraNgoaiBinh();

-- 5. Khi thêm tên quốc gia, kiểm tra tên quốc gia không được trùng với tên quốc gia đã có.
CREATE FUNCTION fn_KiemTraTenQG()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF EXISTS (SELECT 1 FROM QUOCGIA WHERE TENQG = NEW.TENQG) THEN
		RAISE EXCEPTION 'Tên quốc gia % đã tồn tại', NEW.TENQG;
	END IF;
	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_KiemTraTenQG
	BEFORE INSERT ON QUOCGIA
	FOR EACH ROW
	EXECUTE FUNCTION fn_KiemTraTenQG();

-- 6. Khi thêm tên tỉnh thành, kiểm tra tên tỉnh thành không được trùng với tên tỉnh thành đã có.
CREATE FUNCTION fn_KiemTraTenTinh()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF EXISTS (SELECT 1 FROM TINH WHERE TENTINH = NEW.TENTINH) THEN
		RAISE EXCEPTION 'Tên tỉnh % đã tồn tại', NEW.TENTINH;
	END IF;
	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_KiemTraTenTinh
	BEFORE INSERT ON TINH
	FOR EACH ROW
	EXECUTE FUNCTION fn_KiemTraTenTinh();

-- 7. Không cho sửa kết quả của các trận đã diễn ra
CREATE FUNCTION fn_KhongSuaKQ()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF OLD.NGAYTD <= NOW() THEN
		RAISE EXCEPTION 'Trận % đã diễn ra, không được sửa kết quả', OLD.MATRAN;
	END IF;
	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_KhongSuaKQ
	BEFORE UPDATE OF KETQUA ON TRANDAU
	FOR EACH ROW
	EXECUTE FUNCTION fn_KhongSuaKQ();

-- 8. Khi phân công huấn luyện viên cho câu lạc bộ:
-- a. Kiểm tra vai trò của huấn luyện viên chỉ thuộc một trong các vai trò sau: HLV chính, HLV phụ, HLV thể lực, HLV thủ môn .
-- b. Kiểm tra mỗi câu lạc bộ chỉ có tối đa 2 HLV chính.
CREATE FUNCTION fn_KiemTraPhanCongHLV()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	-- 8a. Kiểm tra vai trò của huấn luyện viên chỉ thuộc một trong các vai trò sau: HLV chính, HLV phụ, HLV thể lực, HLV thủ môn .
	IF LOWER(NEW.VAITRO) NOT IN ('hlv chính', 'hlv phụ', 'hlv thể lực', 'hlv thủ môn') THEN
		RAISE EXCEPTION 'Vai trò % không hợp lệ', NEW.VAITRO;
	END IF;

	-- 8b. Kiểm tra mỗi câu lạc bộ chỉ có tối đa 2 HLV chính.
	IF LOWER(NEW.VAITRO) = 'hlv chính'
		AND (SELECT COUNT(*) FROM HLV_CLB
			 WHERE MACLB = NEW.MACLB AND LOWER(VAITRO) = 'hlv chính') >= 2 THEN
		RAISE EXCEPTION 'CLB % đã có 2 HLV chính', NEW.MACLB;
	END IF;

	RETURN NEW;
END;
$$;

CREATE TRIGGER tg_KiemTraPhanCongHLV
	BEFORE INSERT ON HLV_CLB
	FOR EACH ROW
	EXECUTE FUNCTION fn_KiemTraPhanCongHLV();

-- 9. Khi thêm mới một câu lạc bộ thì kiểm tra xem đã có câu lạc bộ trùng tên với câu lạc bộ vừa được thêm hay không?
-- c. chỉ thông báo vẫn cho insert.
-- d. thông báo và không cho insert.

-- 9c. chỉ thông báo vẫn cho insert.
CREATE FUNCTION fn_TenCLB_ThongBao()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF EXISTS (SELECT 1 FROM CAULACBO WHERE TENCLB = NEW.TENCLB) THEN
		RAISE NOTICE 'Đã có câu lạc bộ tên %', NEW.TENCLB;
	END IF;
	RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER tg_KiemTraTenCLB
	BEFORE INSERT ON CAULACBO
	FOR EACH ROW
	EXECUTE FUNCTION fn_TenCLB_ThongBao();

-- 9d. thông báo và không cho insert.
CREATE FUNCTION fn_TenCLB_KhongChoThem()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN 
	IF EXISTS (SELECT 1 FROM CAULACBO WHERE TENCLB = NEW.TENCLB) THEN
		RAISE EXCEPTION 'Đã có câu lạc bộ tên %, không thể thêm', NEW.TENCLB;
	END IF;
	RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER tg_KiemTraTenCLB
	BEFORE INSERT ON CAULACBO
	FOR EACH ROW
	EXECUTE FUNCTION fn_TenCLB_KhongChoThem();

-- 10. Khi sửa tên cầu thủ cho một (hoặc nhiều) cầu thủ thì in ra:
-- e. danh sách mã cầu thủ của các cầu thủ vừa được sửa.
-- f. danh sách mã cầu thủ vừa được sửa và tên cầu thủ mới.
-- g. danh sách mã cầu thủ vừa được sửa và tên cầu thủ cũ.
-- h. danh sách mã cầu thủ vừa được sửa và tên cầu thủ cũ và cầu thủ mới.
-- i. câu thông báo bằng Tiếng Việt:
-- ‘Vừa sửa thông tin của cầu thủ có mã số xxx’ với xxx là mã cầu thủ vừa  được sửa.

-- 10e. danh sách mã cầu thủ của các cầu thủ vừa được sửa.
CREATE FUNCTION fn_SuaTen_e()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Mã cầu thủ: %', NEW.MACT;
	RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER tg_SuaTenCauThu
	AFTER UPDATE OF HOTEN ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_SuaTen_e();

-- 10f danh sách mã cầu thủ vừa được sửa và tên cầu thủ mới.
CREATE FUNCTION fn_SuaTen_f()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Mã cầu thủ: % - Tên mới: %', NEW.MACT, NEW.HOTEN;
	RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER tg_SuaTenCauThu
	AFTER UPDATE OF HOTEN ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_SuaTen_f();

-- 10g. danh sách mã cầu thủ vừa được sửa và tên cầu thủ cũ.
CREATE FUNCTION fn_SuaTen_g()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Mã cầu thủ: % - Tên cũ: %', OLD.MACT, OLD.HOTEN;
	RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER tg_SuaTenCauThu
	AFTER UPDATE OF HOTEN ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_SuaTen_g();

-- 10h. danh sách mã cầu thủ vừa được sửa và tên cầu thủ cũ và cầu thủ mới.
CREATE FUNCTION fn_SuaTen_h()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Mã cầu thủ: % - Tên cũ: % - Tên mới: %', NEW.MACT, OLD.HOTEN, NEW.HOTEN;
	RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER tg_SuaTenCauThu
	AFTER UPDATE OF HOTEN ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_SuaTen_h();

-- 10i. câu thông báo bằng Tiếng Việt: ‘Vừa sửa thông tin của cầu thủ có mã số xxx’ với xxx là mã cầu thủ vừa được sửa.
CREATE FUNCTION fn_SuaTen_i()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	RAISE NOTICE 'Vừa sửa thông tin của cầu thủ có mã số %', NEW.MACT;
	RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER tg_SuaTenCauThu
	AFTER UPDATE OF HOTEN ON CAUTHU
	FOR EACH ROW
	EXECUTE FUNCTION fn_SuaTen_i();