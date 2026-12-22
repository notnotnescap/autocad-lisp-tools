;;; ============================================================================
;;; construction-line.lsp
;;; AutoCAD 2026 (macOS)  --  created 2026-11-13  /  updated 2026-12-14
;;;
;;; Press CL  ->  layer "1a_Constructions" becomes current
;;;           ->  pick a base point and a through point
;;;           ->  one XLINE is created on 1a_Constructions
;;;           ->  the layer that was current before CL is put back
;;;
;;; If layer 1a_Constructions was locked before CL was called, it gets
;;; unlocked during the XLINE session.  (Re-locking is attempted but may
;;; not work on this Mac version.)
;;;
;;; Commands:  CL     (aliased to CLX in acadUser.pgp -- AutoCAD's own CL
;;;                   aliases point at CENTERLINE / COMMANDLINE)
;;;            CLX    (the real command name, type it any time)
;;;
;;; Loaded automatically by acaddoc.lsp in this same folder.
;;; ============================================================================

(setq cl:prev nil)       ; layer that was current before CL
(setq cl:olderr nil)     ; previous *error* handler
(setq cl:waslocked nil)  ; was 1a_Constructions locked before CL?

(defun cl:layer (name / ld)
  ;; Create the layer if it does not exist yet, make sure it is usable
  ;; (thawed + unlocked) and make it current.
  (if (setq ld (tblsearch "LAYER" name))
    (progn
      (if (= 1 (logand 1 (cdr (assoc 70 ld))))        ; frozen?
        (command "_.-LAYER" "_T" name ""))
      (if (= 4 (logand 4 (cdr (assoc 70 ld))))        ; locked?
        (command "_.-LAYER" "_U" name "")))
    (command "_.-LAYER" "_N" name ""))
  (setvar "CLAYER" name)
  (princ))

(defun cl:restore ( )
  ;; put back the layer that was current before CL was pressed
  (if cl:prev
    (progn
      (setvar "CLAYER" cl:prev)
      (princ (strcat "\nBack on layer " cl:prev "."))))
  ;; try to re-lock 1a_Constructions if it was locked before CL
  (if cl:waslocked
    (progn
      (command "_.-LAYER" "LO" "1a_Constructions" "")
      (setq cl:waslocked nil)))
  (setq cl:prev nil)
  (princ))

(defun cl:err (msg)
  ;; also restore the layer when XLINE is cancelled or fails
  (if (and cl:prev (= 0 (logand 1 (getvar "CMDACTIVE"))))
    (setvar "CLAYER" cl:prev))
  (if cl:waslocked
    (progn
      (command "_.-LAYER" "LO" "1a_Constructions" "")
      (setq cl:waslocked nil)))
  (setq cl:prev nil)
  (if cl:olderr (setq *error* cl:olderr))
  (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*")))
    (princ (strcat "\nError: " msg)))
  (princ))

(defun cl:go ( / ld pt1 pt2)
  (setq cl:prev (getvar "CLAYER"))                    ; remember current layer
  (setq cl:olderr *error*)
  (setq *error* cl:err)
  ;; remember whether 1a_Constructions was locked before we touch it
  (setq cl:waslocked
    (if (setq ld (tblsearch "LAYER" "1a_Constructions"))
      (= 4 (logand 4 (cdr (assoc 70 ld))))
      nil))
  (cl:layer "1a_Constructions")
  ;; Collect both points first, then create exactly one XLINE.
  (setq pt1 (getpoint "\nSpecify base point for XLINE: "))
  (if pt1
    (progn
      (setq pt2 (getpoint pt1 "\nSpecify through point: "))
      (if pt2
        (command "_.XLINE" pt1 pt2 ""))))
  (setq *error* cl:olderr)
  (cl:restore))

(defun c:CLX ( / ) (cl:go))
(defun c:CL ( / ) (cl:go))

(princ "\nconstruction-line.lsp loaded -- CL = xline on layer 1a_Constructions.")
(princ)