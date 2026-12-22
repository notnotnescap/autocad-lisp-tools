;; zoom-toggle.lsp — Switch between Trackpad and Mouse zoom settings
;; Trackpad: ZOOMWHEEL=0, ZOOMFACTOR=60
;; Mouse:    ZOOMWHEEL=1, ZOOMFACTOR=20
;;
;; Load with APPLOAD or drop into your AutoCAD Support folder.
;; Then just type: TRACKPAD  or  MOUSE  at the command line.

(defun c:TRACKPAD ()
  (setvar "ZOOMWHEEL" 0)
  (setvar "ZOOMFACTOR" 60)
  (princ "\n🖐️  Trackpad mode: ZOOMWHEEL=0, ZOOMFACTOR=60")
  (princ)
)

(defun c:MOUSE ()
  (setvar "ZOOMWHEEL" 1)
  (setvar "ZOOMFACTOR" 20)
  (princ "\n🖱️  Mouse mode: ZOOMWHEEL=1, ZOOMFACTOR=20")
  (princ)
)

(princ "\nzoom-toggle.lsp loaded. Commands: TRACKPAD, MOUSE")
(princ)
