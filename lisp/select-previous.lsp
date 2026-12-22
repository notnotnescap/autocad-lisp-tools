;;; ============================================================================
;;; select-previous.lsp
;;; AutoCAD 2026 (macOS)  --  created 2026-12-14
;;;
;;;   SP    selects the same objects that were selected for the last command
;;;         (uses AutoCAD's built-in "Previous" selection set)
;;;
;;; If there is no previous selection set, you get a message instead.
;;; Does nothing while another command is active.
;;;
;;; Loaded automatically by acaddoc.lsp in this same folder.
;;; ============================================================================

(defun c:SP ( / ss)
  (if (= 1 (logand 1 (getvar "CMDACTIVE")))
    (princ "\nSP unavailable while a command is active.")
    (progn
      ;; Try implied (grip) selection first, then previous (command) selection
      (setq ss (ssget "_I"))
      (if (null ss) (setq ss (ssget "_P")))
      (if ss
        (progn
          (sssetfirst nil ss)
          (princ (strcat "\n" (itoa (sslength ss)) " object(s) selected from previous set.")))
        (princ "\nNo previous selection set found. Select objects first, then run SP."))))
  (princ))

(princ "\nselect-previous.lsp loaded -- SP = re-select previous selection.")
(princ)

;; Also load construction-line.lsp (CL command)
(load "construction-line.lsp" "\nconstruction-line.lsp not found.")

;; Also load boundary-pick.lsp (BP command)
(load "boundary-pick.lsp" "\nboundary-pick.lsp not found.")