;;; ============================================================================
;;; hatch-3hachures.lsp
;;; AutoCAD 2026 (macOS)  --  installed 2026-11-13  /  updated 2026-12-14
;;;
;;; Press H  ->  layer "3_Hachures" becomes current
;;;          ->  fill is solid (HPNAME = SOLID)
;;;          ->  -HATCH starts straight in boundary mode (Select objects)
;;;          ->  pick the boundary polyline(s) and press Enter once:
;;;              the hatch is created right away, associatively (HPASSOC = 1)
;;;          ->  the layer that was current before H is put back
;;;
;;; If objects are already selected (pick-first) when H is pressed, they are
;;; used directly as the hatch boundary without asking.
;;;
;;; The hatch layer is passed explicitly (-HATCH LAyer), so the hatch always
;;; lands on 3_Hachures whatever the current hatch-layer setting is.
;;;
;;; Commands:  H          (the alias, see acadUser.pgp)
;;;            HATCH3H    (same command, spelled out)
;;;
;;; Loaded automatically by acaddoc.lsp in this same folder.
;;; ============================================================================

(setq h3h:prev nil)      ; layer that was current before H
(setq h3h:olderr nil)    ; previous *error* handler

(defun h3h:layer (name / ld)
  ;; Create the layer if it does not exist yet, make sure it is usable
  ;; (thawed + unlocked) and make it current.
  (if (setq ld (tblsearch "LAYER" name))
    (progn
      (if (= 1 (logand 1 (cdr (assoc 70 ld))))        ; frozen?
        (command "_.-LAYER" "T" name ""))
      (if (= 4 (logand 4 (cdr (assoc 70 ld))))        ; locked?
        (command "_.-LAYER" "U" name "")))
    (command "_.-LAYER" "N" name ""))
  (setvar "CLAYER" name)
  (princ))

(defun h3h:restore ( )
  ;; put back the layer that was current before H was pressed
  (if h3h:prev
    (progn
      (setvar "CLAYER" h3h:prev)
      (princ (strcat "\nBack on layer " h3h:prev "."))))
  (setq h3h:prev nil)
  (princ))

(defun h3h:err (msg)
  ;; also restore the layer when the hatch is cancelled or fails
  (if (and h3h:prev (= 0 (logand 1 (getvar "CMDACTIVE"))))
    (setvar "CLAYER" h3h:prev))
  (setq h3h:prev nil)
  (if h3h:olderr (setq *error* h3h:olderr))
  (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*")))
    (princ (strcat "\nError: " msg)))
  (princ))

(defun h3h:go ( / ss)
  (setq h3h:prev (getvar "CLAYER"))                   ; remember current layer
  (setq h3h:olderr *error*)
  (setq *error* h3h:err)
  (h3h:layer "3_Hachures")
  (setvar "HPASSOC" 1)                                ; associative hatch
  (setvar "HPNAME" "SOLID")                           ; solid fill
  (setvar "HPCOLOR" "BYLAYER")                        ; use layer color
  (if (setq ss (ssget "_I"))                          ; pick-first selection?
    (progn
      (princ "\nLayer 3_Hachures, solid fill. Using pre-selected boundary.")
      (command "_.-HATCH" "LA" "3_Hachures" "S" ss ""))
    (progn
      (princ "\nLayer 3_Hachures, solid fill. Select the boundary object(s).")
      (command "_.-HATCH" "LA" "3_Hachures" "S" pause)))
  ;; The command is still active at this point: one Enter creates the hatch.
  (if (= 1 (logand 1 (getvar "CMDACTIVE")))
    (command ""))
  (setq *error* h3h:olderr)
  (h3h:restore))

(defun c:H ( / ) (h3h:go))
(defun c:HATCH3H ( / ) (h3h:go))

(princ "\nhatch-3hachures.lsp loaded -- H = solid associative hatch on layer 3_Hachures.")
(princ)