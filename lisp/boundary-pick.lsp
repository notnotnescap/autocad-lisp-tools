;;; ============================================================================
;;; boundary-pick.lsp
;;; AutoCAD 2026 (macOS)  --  created 2026-12-15
;;;
;;;   BP    Pick a point inside an enclosed area (bounded by lines, arcs,
;;;         polylines, splines, circles, ellipses, etc.) and a closed
;;;         lightweight polyline boundary is created around that area.
;;;
;;;         Useful for quickly creating hatch boundaries.
;;;
;;; Loaded automatically by select-previous.lsp (which runs first).
;;; ============================================================================

(defun c:BP ( / pt old-cmdecho old-hpbound before after elist)
  (setq old-cmdecho (getvar "CMDECHO"))
  (setq old-hpbound (getvar "HPBOUND"))
  (setvar "CMDECHO" 0)
  (setvar "HPBOUND" 1)  ; create lightweight polyline, not region

  (if (setq pt (getpoint "\nPick internal point for boundary polyline: "))
    (progn
      (setq before (entlast))
      (command "_.-BOUNDARY" pt "")
      (setq after (entlast))

      ;; Check if a new entity was created and it's a polyline
      (if (and after (not (equal after before)))
        (progn
          (setq elist (entget after))
          (if (member (cdr (assoc 0 elist)) '("LWPOLYLINE" "POLYLINE"))
            (progn
              (sssetfirst nil (ssadd after))
              (princ "\nBoundary polyline created and selected."))
            (princ "\nBoundary created but it is not a polyline.")))
        (princ "\nNo closed boundary found at that point.")))
    (princ "\nCancelled."))

  (setvar "HPBOUND" old-hpbound)
  (setvar "CMDECHO" old-cmdecho)
  (princ))

(princ "\nboundary-pick.lsp loaded -- BP = create boundary polyline from internal point.")
(princ)