;;; ============================================================================
;;; draworder-keys.lsp
;;; AutoCAD 2026 (macOS)  --  created 2026-11-13  /  updated 2026-12-14
;;;
;;;   DFF   bring the selection to the FRONT
;;;   DBB   send the selection to the BACK
;;;   DF    move the selection FORWARD  -> above the object(s) you pick next
;;;   DB    move the selection BACKWARD -> under the object(s) you pick next
;;;
;;; If objects are already selected when you start one of these commands, that
;;; selection is used; otherwise the command asks you to select the objects.
;;;
;;; DFF/DBB are currently not working on this Mac version (DRAWORDER option
;;; keywords are rejected by the command parser regardless of prefix).
;;;
;;; Loaded automatically by acaddoc.lsp in this same folder.
;;; ============================================================================

(defun dord:go (mode / ss ref opt)
  (setq ss (ssget "_I"))                     ; objects selected before the command
  (if ss
    (princ "\nUsing the current selection.")
    (progn
      (princ (cond ((= mode "F") "\nSelect objects to bring to front: ")
                   ((= mode "B") "\nSelect objects to send to back: ")
                   ((= mode "A") "\nSelect objects to move forward: ")
                   (t            "\nSelect objects to move backward: ")))
      (setq ss (ssget))))
  (cond
    ((null ss)
     (princ "\nNothing selected."))
    ((= mode "F")
     (command "_.DRAWORDER" ss "" "Front"))
    ((= mode "B")
     (command "_.DRAWORDER" ss "" "Back"))
    (t
     (setq opt (if (= mode "A") "Above" "Under"))
     (princ (if (= mode "A")
              "\nSelect the object(s) they must be drawn above: "
              "\nSelect the object(s) they must be drawn under: "))
     (if (setq ref (ssget))
       (command "_.DRAWORDER" ss "" opt ref "")
       (princ "\nNo reference object picked - nothing moved."))))
  (princ))

(defun c:DFF ( / ) (dord:go "F"))
(defun c:DBB ( / ) (dord:go "B"))
(defun c:DF  ( / ) (dord:go "A"))
(defun c:DB  ( / ) (dord:go "U"))

(princ "\ndraworder-keys.lsp loaded -- DFF (front), DBB (back), DF (forward), DB (backward).")
(princ)