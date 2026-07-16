set-option global tabstop 4
set-option global indentwidth 4
set-option global ui_options terminal_mouse_enable=false
set-option global ui_options terminal_assistant=none
set-option global autocomplete prompt


add-highlighter -override global/ number-lines -relative

# to disable truncating lines that dont fit in window
add-highlighter -override global/ wrap

define-command -override -docstring "open kakrc file" \
    orc -command-completion \
    %{
        edit "%sh{echo $XDG_CONFIG_HOME}/kak/kakrc"
    }

define-command -override -docstring "reload kakrc file" \
	rrc -command-completion \
	%{
		source "%sh{echo $XDG_CONFIG_HOME}/kak/kakrc"
		echo "kakrc has been reloaded!"
	}

define-command -override -docstring "vsplit split tmux vertically" \
	vsplit -params .. -command-completion \
	%{
		tmux-terminal-horizontal kak -c %val{session} -e "%arg{@}"
	}

define-command -override \
	-docstring "copy string from $kak_selection into the system clipboard" \
	myxclip -command-completion \
	%{ nop %sh{ echo -n "$kak_selection" | xsel -b } }

define-command -override -docstring "mkdir for a buffer" \
	mkdir -command-completion \
	%{ nop %sh{ mkdir -p %val{buffile} } }

define-command -override -docstring "open greb scratch buffer" \
	ogrep -command-completion \
	%{
    	e -scratch *grep*
    	set-option buffer filetype grep
	}

define-command -override -docstring "sort golang import" \
	gimport-sort -command-completion \
	%{
    	# awk '{ print length, $0 }' | sort -n | cut -d' ' -f2-
    	# 
    	execute-keys -draft %sh{
        	printf ":echo hello,world<ret>"
    	}
	}

define-command -override -docstring "execute grep and put result into the grap buffer (by :ogrep)" \
	ugrep -params 1 -command-completion \
	%{
    	try %{
        	# nop {%sh{
         #    	echo "fff"
        	# }}

        	echo -debug "Hello from try"
        } catch %{
            echo -debug "Hello from catch"
        }
	}

# define-command -override -docstring "golang build command's wrapper" \
# 	gobuild  -command-completion \
# 	%{ }

# setup lsp-client and enable it
#hook global KakBegin %val{session} %{
eval %sh{kak-lsp}

hook global WinSetOption filetype=(go) %{
    lsp-enable-window
# disable diagnostic
    lsp-inline-diagnostics-disable window
    lsp-diagnostic-lines-disable window
	# set-option global modelinefmt "%opt{lsp_modeline}"
    set-option window modelinefmt "%opt{lsp_modeline} %opt{modelinefmt}"

    map window user l ':enter-user-mode lsp<ret>' -docstring 'LSP mode'

    map window goto d <esc>:lsp-definition<ret> -docstring 'LSP definition'
    map window goto r <esc>:lsp-references<ret> -docstring 'LSP references'
    map window goto y <esc>:lsp-hover<ret> -docstring 'LSP hover'

    map window insert <tab> '<a-;>:try lsp-snippets-select-next-placeholders catch %{ execute-keys -with-hooks <lt>tab> }<ret>' -docstring 'Select next snippet placeholder'

    map window object a '<a-semicolon>lsp-object<ret>' -docstring 'LSP any symbol'
    map window object <a-a> '<a-semicolon>lsp-object<ret>' -docstring 'LSP any symbol'
    map window object f '<a-semicolon>lsp-object Function Method<ret>' -docstring 'LSP function or method'
    map window object t '<a-semicolon>lsp-object Class Interface Module Namespace Struct<ret>' -docstring 'LSP class or module'
    map window object d '<a-semicolon>lsp-diagnostic-object error warning<ret>' -docstring 'LSP errors and warnings'
    map window object D '<a-semicolon>lsp-diagnostic-object error<ret>' -docstring 'LSP errors'

}

map global insert <c-h> <backspace>
map global insert <c-j> <ret>
map global insert <c-w> <esc>bc
map global insert <c-d> <del>
map global insert <c-l> <right>
map global insert <c-H> <left>
map global user y :myxclip<ret>
map global normal <c-n> <c-i>

# to leave from prompt by Ctrl+q
map global prompt <c-q> <esc>
# to leave from insert by Ctrl+q
map global insert <c-q> <esc>

# sort golang import
map global user s "|awk '{ print length, $0 }' | sort -n | cut -d' ' -f2-<ret>"

# >> Vim S analog
# delete lines that was affected by selection and
# enter to insertion mode at beginning of the first
# deleted line
map global user d \<a-:>Gl\<a-\;>GhHd
map global user c \<a-:>Gl\<a-\;>Gic

hook global BufCreate .*\.go %{
	# setup buffer for .go files
	set-option buffer indentwidth 0
}

# set faces for syntax highliting
set-face global function default,default,default
set-face global keyword cyan,default,default
set-face global string bright-cyan,default,default
set-face global value default,default,default
set-face global comment white,default,default
set-face global variable default,default,default
set-face global operator bright-yellow,default,default
set-face global type yellow,default,default

# set faces for menu that show suggestions
# and other things
set-face global MenuBackground default,bright-black,default
set-face global MenuForeground black,yellow,default
set-face global PrimarySelection bright-white,magenta
set-face global Information default,bright-black,default
