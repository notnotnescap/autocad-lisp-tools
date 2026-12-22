(defun util:active ()
  (= 1 (logand 1 (getvar "CMDACTIVE"))))

(defun util:layername (ent / elist)
  (if (setq elist (entget ent))
    (cdr (assoc 8 elist))
    nil))

(defun util:layers-from-ss (ss / i layers layer-name)
  (setq i 0)
  (repeat (sslength ss)
    (setq layer-name (cdr (assoc 8 (entget (ssname ss i)))))
    (if (not (member layer-name layers))
      (setq layers (cons layer-name layers)))
    (setq i (1+ i)))
  layers)

(defun util:get-layers (prompt / ss ent layers)
  (cond
    ((setq ss (ssget "_I")) (util:layers-from-ss ss))
    ((setq ent (entsel prompt)) (list (cdr (assoc 8 (entget (car ent))))))
    (t nil)))

(defun util:layer-cmd (cmd layers)
  (if (null layers)
    (princ "\nNothing selected.")
    (progn
      (setq layer-str (car layers))
      (foreach l (cdr layers)
        (setq layer-str (strcat layer-str "," l)))
      (setq cmd (cond
                  ((= (strcase cmd) "_OFF") "OFF")
                  ((= (strcase cmd) "_LO") "LO")
                  ((= (strcase cmd) "_U") "U")
                  ((= (strcase cmd) "_F") "F")
                  (t cmd)))
      (command "_.-LAYER" cmd layer-str "")
      (princ (strcat "\n" cmd " on " (itoa (length layers)) " layer(s): " layer-str ".")))))

(defun c:SS ( / ss layers all-ss layer-str)
  (if (util:active)
    (princ "\nSS unavailable while another command is active.")
    (if (setq layers (util:get-layers "\nPick an object to select all on its layer: "))
      (progn
        (setq layer-str (car layers))
        (foreach l (cdr layers) (setq layer-str (strcat layer-str "," l)))
        (setq all-ss (ssget "_X" (list (cons 8 layer-str))))
        (sssetfirst nil all-ss)
        (princ (strcat "\n" (itoa (sslength all-ss)) " object(s) selected across " (itoa (length layers)) " layer(s).")))
      (princ "\nNothing selected.")))
  (princ))

(defun c:LO ( / layers)
  (if (util:active)
    (princ "\nLO unavailable while another command is active.")
    (util:layer-cmd "_LO" (util:get-layers "\nPick object on layer to LOCK: ")))
  (princ))

(defun c:LU ( / layers)
  (if (util:active)
    (princ "\nLU unavailable while another command is active.")
    (util:layer-cmd "_U" (util:get-layers "\nPick object on layer to UNLOCK: ")))
  (princ))

(defun c:FO ( / layers)
  (if (util:active)
    (princ "\nFO unavailable while another command is active.")
    (util:layer-cmd "_F" (util:get-layers "\nPick object on layer to FREEZE: ")))
  (princ))

(defun c:LAOFF ( / layers)
  (if (util:active)
    (princ "\nLAOFF unavailable while another command is active.")
    (util:layer-cmd "_OFF" (util:get-layers "\nPick object on layer to turn OFF: ")))
  (princ))

;; M2P conflicts with AutoCAD's _m2p object snap override
;; So we define it as MP (Midpoint) instead
(defun c:MP ( / p1 p2 mp)
  (if (util:active)
    (princ "\nMP unavailable while another command is active.")
    (progn
      (setq p1 (getpoint "\nPick first point: "))
      (if p1
        (progn
          (setq p2 (getpoint p1 "\nPick second point: "))
          (if p2
            (progn
              (setq mp (list (/ (+ (car p1) (car p2)) 2.0)
                             (/ (+ (cadr p1) (cadr p2)) 2.0)
                             (/ (+ (caddr p1) (caddr p2)) 2.0)))
              (command "_.POINT" mp)
              (princ "\nPoint placed at midpoint.")))))))
  (princ))

;; Also keep M2P as an alias (for (c:M2P) calls)
(defun c:M2P ( / p1 p2 mp)
  (c:MP))

(defun c:CPL ( / ss i layer-name before new-ss ent target-ent)
  (if (util:active)
    (princ "\nCPL unavailable while another command is active.")
    (progn
      (setq ss (ssget "_I"))
      (if (null ss) (progn (princ "\nSelect objects to copy to another layer: ") (setq ss (ssget))))
      (if (null ss)
        (princ "\nNothing selected.")
        (progn
          (princ "\nPick an object on the target layer, or press Enter to type: ")
          (setq target-ent (entsel))
          (if target-ent
            (setq layer-name (cdr (assoc 8 (entget (car target-ent)))))
            (progn (setq layer-name (getstring T "\nEnter target layer name: ")) (if (= layer-name "") (setq layer-name nil))))
          (if layer-name
            (progn
              (setq before (entlast))
              (command "_.COPY" ss "" "0,0" "0,0")
              (setq new-ss (ssadd))
              (if before (setq ent (entnext before)) (setq ent (entnext)))
              (while ent (ssadd ent new-ss) (setq ent (entnext ent)))
              (if (> (sslength new-ss) 0)
                (progn (command "_.CHPROP" new-ss "" "_LA" layer-name "") (princ (strcat "\n" (itoa (sslength ss)) " object(s) copied to layer \"" layer-name "\".")))
                (princ "\nNo objects were copied.")))
            (princ "\nNo target layer specified."))))))
  (princ))

(defun c:CPH ( / ss before new-ss ent)
  (if (util:active)
    (princ "\nCPH unavailable while another command is active.")
    (progn
      (setq ss (ssget "_I"))
      (if (null ss) (progn (princ "\nSelect objects to copy to layer 3_Hachures: ") (setq ss (ssget))))
      (if (null ss)
        (princ "\nNothing selected.")
        (progn
          (setq before (entlast))
          (command "_.COPY" ss "" "0,0" "0,0")
          (setq new-ss (ssadd))
          (if before (setq ent (entnext before)) (setq ent (entnext)))
          (while ent (ssadd ent new-ss) (setq ent (entnext ent)))
          (if (> (sslength new-ss) 0)
            (progn (command "_.CHPROP" new-ss "" "_LA" "3_Hachures" "") (princ (strcat "\n" (itoa (sslength ss)) " object(s) copied to layer \"3_Hachures\".")))
            (princ "\nNo objects were copied.")))))
  (princ)))

(defun c:TTMT ( / ss i ent elist inspt txtstr height rot)
  (if (util:active)
    (princ "\nTTMT unavailable while another command is active.")
    (progn
      (princ "\nSelect TEXT objects to convert to MTEXT: ")
      (if (setq ss (ssget '((0 . "TEXT"))))
        (progn
          (setq i 0)
          (repeat (sslength ss)
            (setq ent (ssname ss i))
            (setq elist (entget ent))
            (setq inspt (cdr (assoc 10 elist)))
            (setq txtstr (cdr (assoc 1 elist)))
            (setq height (cdr (assoc 40 elist)))
            (setq rot (cdr (assoc 50 elist)))
            (entdel ent)
            (command "_.MTEXT" inspt "_H" height "_R" rot "" txtstr "")
            (setq i (1+ i)))
          (princ (strcat "\n" (itoa (sslength ss)) " TEXT object(s) converted to MTEXT.")))
        (princ "\nNo TEXT objects selected."))))
  (princ))

(princ "\nutility-commands.lsp loaded -- SS LO LU FO LAOFF CPL CPH MP M2P TTMT.")
(princ)
