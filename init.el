;;; init.el --- Emacs config for JS/TS + C# dev

  ;; Package archives
  (require 'package)
  (add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
  (package-initialize)

  ;; Refresh package list once if needed
  (unless package-archive-contents
    (package-refresh-contents))

  ;; ── Core UX ──────────────────────────────────────────────────────────────────
  (use-package emacs
    :init
    (setq inhibit-startup-message t
          ring-bell-function 'ignore
          make-backup-files nil
          auto-save-default nil
          tab-width 2
          indent-tabs-mode nil
          display-line-numbers-type 'relative)
    :config
    (menu-bar-mode -1)
    (tool-bar-mode -1)
    (scroll-bar-mode -1)
    (global-display-line-numbers-mode 1)
    (global-hl-line-mode 1)
    (electric-pair-mode 1)    ; auto-close brackets
    (show-paren-mode 1)
    ;; Restore last session (open buffers + window layout) on startup
    (setq desktop-restore-eager 10        ; eagerly restore first 10 buffers, lazy-load rest
          desktop-load-locked-desktop t)  ; don't prompt if a stale lock exists
    (desktop-save-mode 1))

  ;; Theme
    (load-theme 'modus-vivendi t)

  ;; ── Font ──────────────────────────────────────────────────────────────────────
  ;; height is in 1/10 pt — 160 = 16pt. Tweak to taste.
  ;; Guarded: if the font isn't installed (e.g. on another machine), keep the default.
  (let ((my-font "BlexMono Nerd Font Mono"))
    (when (find-font (font-spec :family my-font))
      (set-face-attribute 'default     nil :family my-font :height 160)
      (set-face-attribute 'fixed-pitch nil :family my-font)))

  ;; ── Minibuffer / Search ───────────────────────────────────────────────────────
  (use-package vertico                      ; better M-x / file completion
    :ensure t
    :init (vertico-mode))

  (use-package orderless                    ; fuzzy matching
    :ensure t
    :custom
    (completion-styles '(orderless basic))
    (completion-category-defaults nil))

  (use-package consult                      ; enhanced search commands
    :ensure t
    :bind (("C-s"   . consult-line)
           ("C-x b" . consult-buffer)
           ("M-g g" . consult-goto-line)
           ("C-c s" . consult-ripgrep)))   ; search any text across the project

  ;; ── Avy — jump to any visible position (like leap / ace-jump) ────────────────
  (use-package avy
    :ensure t
    :bind (("C-:"   . avy-goto-char-timer)   ; type chars, then jump
           ("M-g w" . avy-goto-word-1)
           ("M-g l" . avy-goto-line)))

  ;; ── Which-key — shows keybindings as you type ─────────────────────────────────
  (use-package which-key
    :ensure t
    :config (which-key-mode))

  ;; ── Project management ────────────────────────────────────────────────────────
  (use-package projectile
    :ensure t
    :bind-keymap ("C-c p" . projectile-command-map)
    :config (projectile-mode 1))

  ;; ── Git ───────────────────────────────────────────────────────────────────────
  (use-package magit
    :ensure t
    :bind ("C-c g" . magit-status))

  ;; ── Completion at point (inline) ──────────────────────────────────────────────
  (use-package corfu
    :ensure t
    :custom
    (corfu-auto t)
    (corfu-auto-delay 0.2)
    :init (global-corfu-mode))

  ;; ── Treesitter grammars (built-in, Emacs 30) ────────────────────────────────
  (setq treesit-language-source-alist
        '((typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
          (tsx        "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
          (javascript "https://github.com/tree-sitter/tree-sitter-javascript")
          (json       "https://github.com/tree-sitter/tree-sitter-json")
          ;; pin to v0.23.1 — master's parser.c is ABI 15, too new for Emacs 30.2 (max ABI 14)
          (c-sharp    "https://github.com/tree-sitter/tree-sitter-c-sharp" "v0.23.1")))

  ;; Map file extensions to treesit modes
  (add-to-list 'auto-mode-alist '("\\.ts\\'"  . typescript-ts-mode))
  (add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
  (add-to-list 'auto-mode-alist '("\\.cs\\'"  . csharp-ts-mode))

  ;; ── LSP via Eglot (built-in) ─────────────────────────────────────────────────
  (use-package eglot
    :hook ((typescript-ts-mode . eglot-ensure)
           (tsx-ts-mode        . eglot-ensure)
           (js-ts-mode         . eglot-ensure)
           (csharp-ts-mode     . eglot-ensure))
    :custom (eglot-autoshutdown t)
    :config
    ;; C# — uses csharp-ls (install: dotnet tool install -g csharp-ls)
    (add-to-list 'eglot-server-programs
                 '(csharp-ts-mode . ("csharp-ls")))
    (define-key eglot-mode-map (kbd "C-c a") #'eglot-code-actions)
    (define-key eglot-mode-map (kbd "C-c r") #'eglot-rename))

  ;; ── Flymake error navigation (stays in current buffer) ───────────────────────
  (with-eval-after-load 'flymake
    (define-key flymake-mode-map (kbd "C-c e") #'flymake-show-buffer-diagnostics)
    (define-key flymake-mode-map (kbd "M-n")   #'flymake-goto-next-error)
    (define-key flymake-mode-map (kbd "M-p")   #'flymake-goto-prev-error))

  ;; ── Keep cursor centered (nvim scrolloff=999) ───────────────────────────────
  (use-package centered-cursor-mode
    :ensure t
    :config (global-centered-cursor-mode))

  ;; ── Minibuffer annotations ────────────────────────────────────────────────────
  (use-package marginalia
    :ensure t
    :init (marginalia-mode))

  ;; ── Embark — act on thing at point / in minibuffer ──────────────────────────
  (use-package embark
    :ensure t
    :bind (("C-."   . embark-act)        ; like a context menu
           ("C-h B" . embark-bindings))) ; list bindings at point
  (use-package embark-consult            ; embark + consult integration
    :ensure t
    :after (embark consult))

  ;; ── Rainbow delimiters ────────────────────────────────────────────────────────
  (use-package rainbow-delimiters
    :ensure t
    :hook (prog-mode . rainbow-delimiters-mode))

  ;; ── Format on save (eslint --fix + prettier for JS/TS, csharpier for C#) ─────
  (use-package apheleia
    :ensure t
    :config
    (setf (alist-get 'csharpier apheleia-formatters)
          '("dotnet" "csharpier" "--write" filepath))
    ;; eslint --fix, in place. `npx' (symbol) makes apheleia resolve the
    ;; project-local node_modules/.bin/eslint automatically.
    (setf (alist-get 'eslint apheleia-formatters)
          '(npx "eslint" "--fix" inplace))
    (setf (alist-get 'csharp-ts-mode     apheleia-mode-alist) 'csharpier)
    ;; JS/TS: run eslint --fix first, THEN prettier (list = sequential)
    (setf (alist-get 'typescript-ts-mode apheleia-mode-alist) '(eslint prettier))
    (setf (alist-get 'tsx-ts-mode        apheleia-mode-alist) '(eslint prettier))
    (setf (alist-get 'js-ts-mode         apheleia-mode-alist) '(eslint prettier))
    (setf (alist-get 'json-ts-mode       apheleia-mode-alist) 'prettier)
    (apheleia-global-mode +1))

  ;; ── ESLint diagnostics (alongside eglot/tsserver) ───────────────────────────
  (use-package flymake-eslint
    :ensure t
    :config
    (setq flymake-eslint-prefer-json-diagnostics t)
    (defun my/enable-flymake-eslint ()
      "Enable flymake-eslint using the project-local eslint, if present.
Does nothing (no error) when the project has no eslint installed."
      (when-let* ((root (locate-dominating-file
                         (or buffer-file-name default-directory) "node_modules"))
                  (bin (seq-find
                        #'file-executable-p
                        (list (expand-file-name "node_modules/.bin/eslint.cmd" root)
                              (expand-file-name "node_modules/.bin/eslint" root)))))
        (setq-local flymake-eslint-executable-name bin)
        (flymake-eslint-enable)))
    :hook ((typescript-ts-mode tsx-ts-mode js-ts-mode) . my/enable-flymake-eslint))

  ;; ── Git change bars in the fringe ────────────────────────────────────────────
  (use-package diff-hl
    :ensure t
    :config
    (global-diff-hl-mode)
    (add-hook 'magit-pre-refresh-hook  #'diff-hl-magit-pre-refresh)
    (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh))

  ;; markdown-mode lets eglot fontify code blocks in LSP hover docs
  (use-package markdown-mode
    :ensure t)

  ;; ── Hover docs in a floating box ─────────────────────────────────────────────
  (use-package eldoc-box
    :ensure t
    :hook (eglot-managed-mode . eldoc-box-hover-at-point-mode))

  ;; ── Visual undo tree ─────────────────────────────────────────────────────────
  (use-package vundo
    :ensure t
    :bind ("C-c u" . vundo))

  ;; ── Snippets ──────────────────────────────────────────────────────────────────
  (use-package yasnippet
    :ensure t
    :config (yas-global-mode 1))

  (use-package yasnippet-snippets
    :ensure t)

  ;; ── Project run commands (HisPlatformWebApp) ─────────────────────────────────
  (load (expand-file-name "his-platform.el" user-emacs-directory) t)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
