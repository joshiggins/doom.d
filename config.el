;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

;; dont overwrite controlpersist in ssh
(customize-set-variable 'tramp-use-connection-share nil)

;; treemacs follows project
(after! treemacs
  (treemacs-project-follow-mode 1))

;; richer git colouring: per-file status propagated up to parent dirs
(setq +treemacs-git-mode 'deferred)

;; sidebar follows the file you're editing
(after! treemacs
  (treemacs-follow-mode 1))

;; shortcuts to select window
(map! :leader
      :desc "Window 1" "1" #'winum-select-window-1
      :desc "Window 2" "2" #'winum-select-window-2
      :desc "Window 3" "3" #'winum-select-window-3
      :desc "Window 4" "4" #'winum-select-window-4
      :desc "Window 5" "5" #'winum-select-window-5
      :desc "Window 6" "6" #'winum-select-window-6
      :desc "Window 7" "7" #'winum-select-window-7
      :desc "Window 8" "8" #'winum-select-window-8
      :desc "Window 9" "9" #'winum-select-window-9
      :desc "Treemacs" "0" #'treemacs-select-window)

;; show modeline in vterm
(remove-hook 'vterm-mode-hook #'mode-line-invisible-mode)

;; modeline status plain text instead of the circled icon
(setq doom-modeline-modal-icon nil)

;; modeline status single-letter tags
(setq evil-normal-state-tag   " N "
      evil-insert-state-tag   " I "
      evil-motion-state-tag   " M "
      evil-operator-state-tag " O "
      evil-replace-state-tag  " R "
      evil-emacs-state-tag    " E "
      ;; visual dispatches through per-selection-type tags,
      ;; so char/line/block stay distinguishable
      evil-visual-char-tag    " V "
      evil-visual-line-tag    " Vl "
      evil-visual-block-tag   " Vb ")

;; modeline badge look
(custom-set-faces!
  '(doom-modeline-evil-normal-state   :inherit doom-modeline-info                     :inverse-video t :weight bold)
  `(doom-modeline-evil-insert-state :foreground ,(doom-color 'orange) :inverse-video t :weight bold)
  `(doom-modeline-evil-visual-state :foreground ,(doom-color 'magenta) :inverse-video t :weight bold)
  '(doom-modeline-evil-motion-state   :inherit (doom-modeline font-lock-doc-face)     :inverse-video t :weight bold :slant normal)
  '(doom-modeline-evil-replace-state  :inherit doom-modeline-urgent                   :inverse-video t :weight bold)
  '(doom-modeline-evil-emacs-state    :inherit (doom-modeline font-lock-builtin-face) :inverse-video t :weight bold)
  '(doom-modeline-evil-operator-state :inherit doom-modeline-info                     :inverse-video t :weight bold))

;; modeline window number format [n]
(setq doom-modeline-unicode-number nil)
(defadvice! my/bracketed-window-number-a (fn &rest args)
  :around #'doom-modeline-segment--window-number
  (when-let* ((num (apply fn args)))
    (propertize (format " [%s] " (string-trim num))
                'face (get-text-property 0 'face num))))

(after! persp-mode
  (defun my/workspace-tab-bar-tab (name index current-name)
    "Return tab-bar keymap entries for workspace NAME at INDEX, mouse-1 to switch."
    (append
     (when (> index 1)
       `((,(intern (format "sep-%d" index)) menu-item " " ignore)))
     `((,(intern (format "workspace-%d" index))
        menu-item
        ,(propertize (format " [%d] %s " index name)
                     'face (if (equal name current-name)
                               '+workspace-tab-selected-face
                             '+workspace-tab-face))
        ,(lambda () (interactive) (+workspace/switch-to (1- index)))
        :help ,(format "Switch to workspace %s" name)))))

  (defun my/workspace-tab-bar-items ()
    (let ((current-name (+workspace-current-name)))
      (cl-loop for name in (+workspace-list-names)
               for i from 1
               append (my/workspace-tab-bar-tab name i current-name))))
  ;; tab-bar caches items by their text; switching workspaces only changes
  ;; which entry is *highlighted* (faces, not text), so the bar never
  ;; redraws. Emitting the current name invisibly busts the cache.
  (defun my/workspace-tab-bar-cache-key ()
    `((cache-key menu-item
       ,(propertize (+workspace-current-name) 'invisible t) ignore)))
  (setq tab-bar-format '(my/workspace-tab-bar-items
                         tab-bar-format-align-right
                         my/workspace-tab-bar-cache-key))
  (tab-bar-mode +1))

;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
