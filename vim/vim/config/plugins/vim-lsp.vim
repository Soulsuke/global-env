"-----------------------------------------------------------------------------"
"-- General settings                                                        --"
"-----------------------------------------------------------------------------"

" Diagnostics: signs only (I>, E>...) by default; the inline text is opt-in
" (toggle with <leader>l, see keybindings.vim):
let g:lsp_diagnostics_virtual_text_enabled = 0
let g:lsp_diagnostics_signs_enabled = 1
let g:lsp_diagnostics_virtual_text_delay = 200

function! LspToggleVirtualText() abort
  if g:lsp_diagnostics_virtual_text_enabled
    call lsp#internal#diagnostics#virtual_text#_disable()
    let g:lsp_diagnostics_virtual_text_enabled = 0
    echo "LSP diagnostics text: off"
  else
    let g:lsp_diagnostics_virtual_text_enabled = 1
    call lsp#internal#diagnostics#virtual_text#_enable()
    " vim-lsp only draws on new diagnostics or insert-mode events, so nudge
    " it to render the diagnostics it already has:
    silent! doautocmd <nomodeline> InsertLeave
    echo "LSP diagnostics text: on"
  endif
endfunction
command! LspToggleVirtualText call LspToggleVirtualText()

" Restart ruby-lsp so it re-reads .rubocop.yml and drops stale diagnostics:
function! LspRestartRuby() abort
  silent! call lsp#stop_server( "ruby-lsp" )
  " Give the process a moment to exit, then re-open the buffer to restart it:
  call timer_start( 500, { -> execute( "silent! edit" ) } )
endfunction
command! LspRestartRuby call LspRestartRuby()

" Text sync workaround.
" Since March 2026 (vim-lsp #1653/#1657) vim-lsp tracks edits with
" listener_add(), and whenever more than one change piles up between two syncs
" (read: any typing) it sends the whole buffer as a range-less change. That's
" allowed by the LSP spec, but ruby-lsp (0.26.x) assumes every change has a
" range and raises on didChange, so it never sees the edit: stale diagnostics,
" dead completion, and so on until the server gets restarted.
" Turning the listener off makes vim-lsp fall back to diffing the buffer, which
" always produces ranged changes.
" Remove once either side is fixed upstream.
function! s:disable_lsp_listener() abort
  " Load the real thing first, so autoload won't clobber the overrides later:
  runtime autoload/lsp/internal/listener.vim

  function! lsp#internal#listener#is_enabled() abort
    return 0
  endfunction

  function! lsp#internal#listener#start( buf ) abort
  endfunction
endfunction

augroup lsp_listener_workaround
  au!
  autocmd User lsp_setup call s:disable_lsp_listener()
augroup END

function! s:on_lsp_buffer_enabled_settings() abort
  setlocal omnifunc=lsp#complete
  setlocal signcolumn=yes
endfunction

augroup lsp_install
  au!
  autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled_settings()
augroup END



"-----------------------------------------------------------------------------"
"-- ruby-lsp                                                                --"
"-----------------------------------------------------------------------------"

" If we are in a structured ruby project we need some special care:
if !empty( g:ruby_root )
  " If we have a bundle executable AND it has its own ruby-lsp:
  if !empty( g:ruby_bundle ) &&
  \  !empty( system( g:ruby_bundle . " list | grep ruby-lsp" ) )
    au User lsp_setup call lsp#register_server( {
    \   "name": "ruby-lsp",
    \   "cmd": {
    \     server_info -> [
    \       "/bin/sh",
    \       "-c",
    \       "cd " . shellescape( g:ruby_root ) . " && " .
    \         g:ruby_bundle . " exec ruby-lsp"
    \     ]
    \   },
    \   "allowlist": [ "ruby", "eruby" ],
    \   "root_uri": {
    \     server_info -> lsp#utils#path_to_uri( g:ruby_root )
    \   }
    \ } )

  " Otherwise, use system-wide ruby-lsp if available:
  elseif executable( "ruby-lsp" )
    au User lsp_setup call lsp#register_server( {
    \   "name": "ruby-lsp",
    \   "cmd": { server_info -> [ "ruby-lsp" ] },
    \   "allowlist": [ "ruby", "eruby" ],
    \   "root_uri": {
    \     server_info -> lsp#utils#path_to_uri( g:ruby_root )
    \   }
    \ } )
  endif

" Otherwise, use system-wide ruby-lsp if available:
elseif executable( "ruby-lsp" )
  au User lsp_setup call lsp#register_server( {
  \   "name": "ruby-lsp",
  \   "cmd": { server_info -> [ "ruby-lsp" ] },
  \   "allowlist": [ "ruby", "eruby" ]
  \ } )
endif

