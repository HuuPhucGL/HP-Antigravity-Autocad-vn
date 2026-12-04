;;; TEN LENH : HP-THU
;;; CONG DUNG: Lenh thu ket noi - ve 1 hinh chu nhat 1000 x 500 (mm) tren layer HP-THU
;;;            va ghi so lieu kiem chung (so doi tuong, dien tich) ra file hp_thu_ketqua.txt canh ban ve.
;;; CACH DUNG: APPLOAD nap file, go HP-THU (hoac chay ngam bang chay_thu.ps1)
;;; NGAY VIET: 04/12/2026
(defun c:HP-THU (/ ss tong f e)
  (command "_.UNDO" "_BE")                       ; gom thao tac
  ;; tao layer HP-THU mau 3 neu chua co
  (if (not (tblsearch "LAYER" "HP-THU"))
    (entmake '((0 . "LAYER") (100 . "AcDbSymbolTableRecord") (100 . "AcDbLayerTableRecord")
               (2 . "HP-THU") (70 . 0) (62 . 3) (6 . "Continuous"))))
  ;; ve hinh chu nhat kin bang LWPOLYLINE
  (entmake '((0 . "LWPOLYLINE") (100 . "AcDbEntity") (8 . "HP-THU") (100 . "AcDbPolyline")
             (90 . 4) (70 . 1)
             (10 0.0 0.0) (10 1000.0 0.0) (10 1000.0 500.0) (10 0.0 500.0)))
  (command "_.UNDO" "_E")
  ;; kiem chung: dem lai doi tuong tren layer va tinh dien tich
  (setq ss (ssget "X" '((8 . "HP-THU"))) tong 0.0)
  (if ss
    (progn
      (setq e (ssname ss 0))
      (command "_.AREA" "_O" e)
      (setq tong (getvar "AREA"))))
  (setq f (open (strcat (getvar "DWGPREFIX") "hp_thu_ketqua.txt") "w"))
  (write-line (strcat "SO_DOI_TUONG=" (itoa (if ss (sslength ss) 0))) f)
  (write-line (strcat "DIEN_TICH_MM2=" (rtos tong 2 0)) f)
  (close f)
  (princ "\nHP-THU: da ve hinh chu nhat 1000x500 va ghi hp_thu_ketqua.txt")
  (princ))
