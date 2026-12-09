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

;; open files from the sidebar in the last used window that isn't a terminal
(defun my/treemacs-target-window ()
  "Return the most recently used window fit to show a file from treemacs."
  (let (best)
    (dolist (win (window-list (selected-frame) 'never) best)
      (unless (or (window-dedicated-p win)
                  (window-parameter win 'window-side)
                  (with-current-buffer (window-buffer win)
                    (derived-mode-p 'vterm-mode 'treemacs-mode)))
        (when (or (null best)
                  (> (window-use-time win) (window-use-time best)))
          (setq best win))))))

(after! treemacs
  (defun my/treemacs-visit-node (&optional arg)
    "Open the current file or tag in `my/treemacs-target-window'."
    (interactive "P")
    (run-hook-with-args
     'treemacs-after-visit-functions
     (treemacs--execute-button-action
      :window (my/treemacs-target-window)
      :file-action (find-file (treemacs-safe-button-get btn :path))
      :dir-action (dired (treemacs-safe-button-get btn :path))
      :tag-section-action (treemacs--visit-or-expand/collapse-tag-node btn arg nil)
      :tag-action (treemacs--goto-tag btn)
      :window-arg arg
      :ensure-window-split t
      :no-match-explanation "Node is neither a file, a directory or a tag - nothing to do here.")))

  (setq treemacs-default-visit-action #'my/treemacs-visit-node)
  (dolist (state '(file-node-open file-node-closed))
    (setf (alist-get state treemacs-doubleclick-actions-config)
          #'my/treemacs-visit-node))

  ;; single click runs the double click action: toggle dirs, open files
  (define-key treemacs-mode-map [mouse-1] #'treemacs-single-click-expand-action))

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

;; focus the new window after a split (evil parks point in the old one)
(setq evil-split-window-below t
      evil-vsplit-window-right t)

;; ...and ask what to put in it, instead of cloning the current buffer
(defun my/split-magit-here ()
  "Open `magit-status' in the selected window."
  (require 'magit)
  (let ((magit-display-buffer-function
         (lambda (buffer) (display-buffer buffer '(display-buffer-same-window)))))
    (call-interactively #'magit-status)))

(defvar my/split-actions
  `(("empty buffer" . ,#'evil-buffer-new)
    ("find file"    . ,(lambda () (call-interactively #'find-file)))
    ("vterm"        . ,(lambda () (+vterm/here nil)))
    ("magit"        . ,#'my/split-magit-here)
    ("same buffer"  . ,#'ignore))
  "What `my/split-read-action' offers, as an alist of label to thunk.")

(defun my/split-read-action ()
  "Ask what to open in a new split. Returns a function of no arguments."
  ;; keep the candidates in the order above rather than vertico's default sort
  (let ((table (lambda (str pred action)
                 (if (eq action 'metadata)
                     '(metadata (display-sort-function . identity)
                                (cycle-sort-function . identity))
                   (complete-with-action action my/split-actions str pred)))))
    (cdr (assoc (completing-read "Open in new window: " table nil t)
                my/split-actions))))

(defun my/split-window-with-action (split-fn &optional count)
  "Ask what to open, split with SPLIT-FN and COUNT, then fill the new window.
Aborting the action (e.g. C-g at the file prompt) closes the new window again."
  (let ((action (my/split-read-action)))
    (funcall split-fn count)
    (condition-case nil
        (funcall action)
      (quit (delete-window)))))

(defun my/window-split (&optional count)
  "Split the window below, choosing what to open in it."
  (interactive "P")
  (my/split-window-with-action #'evil-window-split count))

(defun my/window-vsplit (&optional count)
  "Split the window to the right, choosing what to open in it."
  (interactive "P")
  (my/split-window-with-action #'evil-window-vsplit count))

(map! :map evil-window-map
      :desc "Split window"           "s" #'my/window-split
      :desc "Split window (clone)"   "S" #'evil-window-split
      :desc "Split window vertically"         "v" #'my/window-vsplit
      :desc "Split window vertically (clone)" "V" #'evil-window-vsplit)

;; show modeline in vterm
(remove-hook 'vterm-mode-hook #'mode-line-invisible-mode)

;; raise vterm scrollback to its hard cap
(after! vterm
  (setq vterm-max-scrollback 100000))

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

;; daemon sessions: reconnect to the workspace you left, layout and all.
;; Doom hands every new frame a fresh, empty workspace and kills it again when
;; the frame dies, so quitting a lone emacsclient frame with `SPC q q' throws
;; the layout away. Instead, keep the last frame's workspace and reattach to it.
(after! persp-mode
  (defvar my/workspaces-last-frame-workspace nil
    "Workspace the last client frame was on when it went away.")

  (defun my/workspaces-reattach-frame-fn (frame &optional new-frame-p)
    "Reattach FRAME to the workspace the last frame was on.
Falls back to Doom's `+workspaces-associate-frame-fn' when other frames are
already open, so extra frames still get a workspace of their own."
    (when persp-mode
      (if (cdr-safe (persp-frame-list-without-daemon))
          (+workspaces-associate-frame-fn frame new-frame-p)
        (with-selected-frame frame
          (let ((name (cl-find-if #'+workspace-exists-p
                                  (list my/workspaces-last-frame-workspace
                                        persp-last-persp-name
                                        +workspaces-main))))
            (if (equal (+workspace-current-name) name)
                ;; already on it; just put its windows back
                (persp-restore-window-conf frame (get-frame-persp frame))
              (+workspace-switch name t)))
          (set-frame-parameter frame 'workspace (+workspace-current-name))
          (persp-set-frame-buffer-predicate frame)
          (run-at-time 0.1 nil #'+workspace/display)))
      ;; `server-execute' switches the new frame's window to
      ;; `initial-buffer-choice' (or *scratch*) once the frame is up, which
      ;; would clobber the buffer we just restored into it. Point it at
      ;; whatever this frame is already showing -- and only this frame, since
      ;; the setting outlives the connection.
      (when new-frame-p
        (setq initial-buffer-choice
              (lambda ()
                (and (frame-live-p frame)
                     (eq frame (selected-frame))
                     (window-buffer (frame-selected-window frame))))))))

  (defun my/workspaces-keep-last-workspace-h (&optional frame)
    "Kill FRAME's workspace as Doom does, unless it's the last frame standing.
The last one is remembered instead, for the next client to reattach to."
    (if (cdr-safe (persp-frame-list-without-daemon))
        (+workspaces-delete-associated-workspace-h frame)
      (let ((name (safe-persp-name (get-frame-persp (or frame (selected-frame))))))
        (setq my/workspaces-last-frame-workspace
              (unless (equal name persp-nil-name) name)))))

  (setq persp-emacsclient-init-frame-behaviour-override
        #'my/workspaces-reattach-frame-fn)
  (remove-hook 'delete-frame-functions #'+workspaces-delete-associated-workspace-h)
  (remove-hook 'server-done-hook       #'+workspaces-delete-associated-workspace-h)
  (add-hook 'delete-frame-functions #'my/workspaces-keep-last-workspace-h)
  (add-hook 'server-done-hook       #'my/workspaces-keep-last-workspace-h))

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

;; bitmap font in graphical frames
(setq doom-font (font-spec :family "Terminus" :size 20))

;; must fit the 16 ascent and 4 descent of terminus as a taller glyph grows the line
(setq doom-symbol-font (font-spec :family "Adwaita Mono" :size 14))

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
