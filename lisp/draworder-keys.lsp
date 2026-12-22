;;; ============================================================================
;;; draworder-keys.lsp
;;; AutoCAD 2026 (macOS)  --  created 2026-11-13  /  updated 2026-12-22
;;;
;;;   DFF   bring the selection to the FRONT
;;;   DBB   send the selection to the BACK
;;;   DF    move the selection FORWARD  -> above the object(s) you pick next
;;;   DB    move the selection BACKWARD -> under the object(s) you pick next
;;;
;;; If objects are already selected when you start one of these commands, that
;;; selection is used; otherwise the command asks you to select the objects.
;;;
;;; macOS quirk (AutoCAD 2026): when DRAWORDER is left to prompt for the
;;; ordering option it shows a popup and rejects option keywords typed at the
;;; prompt ("Invalid option keyword"), so the old call
;;;     (command "_.DRAWORDER" ss "" "Front")
;;; left the command stuck waiting for input.  The workaround is to make the
;;; selection "pickfirst" with sssetfirst and pass the option as the FIRST
;;; input, which skips the interactive option prompt entirely.  For DF/DB the
;;; command then asks for the reference objects itself, so you pick them at
;;; DRAWORDER's own "Select reference objects:" prompt.
;;;
;;; Loaded automatically by acaddoc.lsp in this same folder.
;;; ============================================================================

(defun dord:frontback (ss opt)
  ;; DFF/DBB: make the selection pickfirst and pass the option as the first
  ;; input so the interactive option prompt (and its popup) never appears.
  ;; If the option was not consumed for any reason, cancel the leftover
  ;; command instead of leaving the user stuck in it.
  (sssetfirst nil ss)
  (command "_.DRAWORDER" opt)
  (if (= 1 (logand 1 (getvar "CMDACTIVE")))
    (command)))

(defun dord:aboveunder (ss opt)
  ;; DF/DB: same pickfirst trick for the option; the command then prompts for
  ;; the reference objects itself, so the user picks them at that prompt.
  (sssetfirst nil ss)
  (command "_.DRAWORDER" opt)
  (princ))

(defun dord:go (mode / ss opt)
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
     (dord:frontback ss "Front"))
    ((= mode "B")
     (dord:frontback ss "Back"))
    (t
     (setq opt (if (= mode "A") "Above" "Under"))
     (dord:aboveunder ss opt)))
  (princ))

(defun c:DFF ( / ) (dord:go "F"))
(defun c:DBB ( / ) (dord:go "B"))
(defun c:DF  ( / ) (dord:go "A"))
(defun c:DB  ( / ) (dord:go "U"))

(princ "\ndraworder-keys.lsp loaded -- DFF (front), DBB (back), DF (forward), DB (backward).")
(princ)