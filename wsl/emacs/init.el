;;; init.el --- A small, general-purpose Emacs setup -*- lexical-binding: t; -*-

;;; Commentary:
;; Use Emacs 30's built-in features before adding community packages.
;; C means Ctrl and M means Alt (or Esc) throughout Emacs.

;;; Code:

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

;; Keep commands such as M-x customize from modifying this file.
(setopt custom-file (locate-user-emacs-file "custom.el"))

;;; Editing and files

(setopt
 use-short-answers t
 inhibit-startup-screen t
 ring-bell-function #'ignore
 require-final-newline t
 tab-width 4
 indent-tabs-mode nil
 scroll-margin 3
 scroll-conservatively 101
 mouse-yank-at-point t
 isearch-lazy-count t
 enable-recursive-minibuffers t
 read-extended-command-predicate #'command-completion-default-include-p
 completions-detailed t
 completion-styles '(basic partial-completion flex)
 completion-cycle-threshold 3
 tab-always-indent 'complete
 recentf-max-saved-items 200
 auto-revert-verbose nil
 dired-dwim-target t
 dired-kill-when-opening-new-dired-buffer t
 dired-listing-switches "-alh --group-directories-first")

;; Keep backup and auto-save files out of source directories.
(let ((backup-directory (locate-user-emacs-file "backups/"))
      (auto-save-directory (locate-user-emacs-file "auto-save/")))
  (make-directory backup-directory t)
  (make-directory auto-save-directory t)
  (setopt backup-directory-alist `((".*" . ,backup-directory))
          auto-save-file-name-transforms `((".*" ,auto-save-directory t))
          backup-by-copying t
          version-control t
          kept-old-versions 2
          kept-new-versions 6
          delete-old-versions t))

(savehist-mode 1)                 ; Remember minibuffer history.
(recentf-mode 1)                  ; Remember recently opened files.
(save-place-mode 1)               ; Restore the cursor position in files.
(global-auto-revert-mode 1)       ; Reload files changed outside Emacs.
(delete-selection-mode 1)         ; Replace selected text when typing.
(show-paren-mode 1)
(column-number-mode 1)
(winner-mode 1)                   ; Undo/redo window-layout changes.

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'electric-pair-local-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'visual-line-mode)

;; Without an active region, M-w and C-w copy or kill whole lines.
;; A numeric prefix selects that many lines; an active region keeps
;; the standard Emacs behavior.
(use-package whole-line-or-region
  :ensure t
  :config
  (whole-line-or-region-global-mode 1))

;; Expand the region semantically.  After the initial invocation, use
;; = to expand, - to contract, and 0 to reset.  C-c = is a terminal-safe
;; alternative on terminals that cannot encode C-= distinctly.
(use-package expand-region
  :ensure t
  :bind (("C-=" . er/expand-region)
         ("C-c =" . er/expand-region)))

;;; Appearance

(load-theme 'modus-vivendi t)
(global-hl-line-mode 1)
(setopt display-line-numbers-type 'relative
        display-line-numbers-current-absolute t
        display-line-numbers-width-start t)

;; Let the terminal own the background color, opacity, and background image.
(unless (display-graphic-p)
  (dolist (face '(default fringe line-number line-number-current-line hl-line))
    (set-face-background face "unspecified-bg"))
  ;; Keep the current line visible without painting an opaque background.
  (set-face-attribute 'hl-line nil :underline t))

;;; Discovery and completion

;; After a prefix such as C-x or C-c, show commands that can follow it.
(setopt which-key-idle-delay 0.35
        which-key-idle-secondary-delay 0.05
        which-key-max-description-length 32)
(which-key-mode 1)

;; Display M-x, C-x C-f, and other completion candidates vertically.
(fido-vertical-mode 1)

(keymap-global-set "C-x C-b" #'ibuffer)
(keymap-global-set "C-c n" #'display-line-numbers-mode)
(keymap-global-set "C-c r" #'recentf-open)

;;; Documents

(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" "\\.markdown\\'")
  :custom
  ;; Pandoc converts Markdown to HTML for previews; no preview server is needed.
  (markdown-command "pandoc"))
;; C-c C-c l: toggle a rendered EWW preview, refreshed after each save.
;; C-c C-c p: open a one-off preview in the default browser.
;; C-c C-x C-m: toggle visibility of Markdown markup characters.

(with-eval-after-load 'org
  (setopt org-startup-indented t
          org-hide-leading-stars t
          org-ellipsis " ▾"
          org-return-follows-link t
          org-src-tab-acts-natively t
          org-edit-src-content-indentation 0))

;;; Language servers

;; Start a server on demand with M-x eglot.  Standard commands include
;; M-. (definition), M-? (references), and C-h . (documentation at point).
(with-eval-after-load 'eglot
  (setopt eglot-autoshutdown t
          eglot-extend-to-xref t
          ;; JSON-RPC event logs can consume substantial memory and CPU.
          eglot-events-buffer-config '(:size 0 :format full))
  (keymap-set eglot-mode-map "C-c l a" #'eglot-code-actions)
  (keymap-set eglot-mode-map "C-c l f" #'eglot-format-buffer)
  (keymap-set eglot-mode-map "C-c l r" #'eglot-rename))

(when (file-exists-p custom-file)
  (load custom-file))

(provide 'init)
;;; init.el ends here
