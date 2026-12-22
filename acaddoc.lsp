;; =============================================================================
;; acaddoc.lsp — Master AutoLISP Loader
;; Part of the AutoCAD LISP Tools repo
;; =============================================================================
;;
;; Loaded by the bootstrap acaddoc.lsp in AutoCAD's Support folder.
;; Expects the variable _acad-repo-dir to be set to this repo's root path.
;;
;; To use without the installer: set _acad-repo-dir before loading, e.g.:
;;   (setq _acad-repo-dir "/path/to/AutoCAD")
;;   (load (strcat _acad-repo-dir "/acaddoc.lsp"))
;;

(if _acad-repo-dir
  (progn

    ;; Order matters — load files that others depend on first.
    ;; (select-previous.lsp also loads construction-line.lsp and
    ;;  boundary-pick.lsp as bypass chain — harmless no-op if already loaded)

    (load (strcat _acad-repo-dir "/lisp/select-previous.lsp")   "\n  *** select-previous.lsp not found ***")
    (load (strcat _acad-repo-dir "/lisp/hatch-3hachures.lsp")  "\n  *** hatch-3hachures.lsp not found ***")
    (load (strcat _acad-repo-dir "/lisp/draworder-keys.lsp")   "\n  *** draworder-keys.lsp not found ***")
    (load (strcat _acad-repo-dir "/lisp/utility-commands.lsp") "\n  *** utility-commands.lsp not found ***")
    (load (strcat _acad-repo-dir "/lisp/construction-line.lsp")"\n  *** construction-line.lsp not found ***")
    (load (strcat _acad-repo-dir "/lisp/boundary-pick.lsp")    "\n  *** boundary-pick.lsp not found ***")
    (load (strcat _acad-repo-dir "/lisp/zoom-toggle.lsp")      "\n  *** zoom-toggle.lsp not found ***")

    (princ "\nAutoCAD LISP tools loaded.")
  )
  (princ "\n*** _acad-repo-dir not set. Run install.py or set it manually. ***")
)

(princ)