#!/usr/bin/env bash

function new-session-with-repo() {
# コマンド入力中に押した場合、その入力を一時退避する（キャンセル後に復元されます）
  zle push-line
  
  # コマンドラインに 'tm' をセット
  BUFFER="tm"
  
  # Enterキーを押して実行
  zle accept-line
}

zle -N new-session-with-repo
bindkey '^e' new-session-with-repo

function fzf-z-search() {
  # 1. コマンドラインに何か入力されている場合は、通常の Ctrl+W（直前の単語を削除）
  if [[ -n "$BUFFER" ]]; then
    zle backward-kill-word
    return
  fi

  # 2. 以下は、完全に空の状態で Ctrl+W を押した時のみ実行される
  zle -I
  
  # SC2155対策: 変数の宣言と代入を分ける
  local res
  # SC2259対策: </dev/tty を外し、純粋なパイプにする
  res=$(z | sort -rn | cut -c 12- | fzf)
  
  if [[ -n "$res" ]]; then
    # shellcheck disable=SC2296
    BUFFER="cd ${(q)res}"
    zle .accept-line
  else
    # fzfをキャンセルした場合はプロンプトを綺麗に再描画する
    zle reset-prompt
  fi
}

zle -N fzf-z-search
bindkey "^w" fzf-z-search

function fbr() {
  local branches branch
  # git branch -a は今のブランチに "*" が付き、それが git checkout '*'（変更の破棄）になるので、名前だけを出す
  branches=$(git for-each-ref --format='%(refname:short)' refs/heads refs/remotes) &&
  branch=$(echo "$branches" | fzf +m) &&
  git checkout "$branch" -- # 末尾の -- で、ファイル指定ではなくブランチとして扱う
}

zle -N fbr
bindkey '^b' fbr

function fzf-select-history() {
    # 1. history -n -r 1 : 履歴を番号なし、逆順で取得
    # 2. sed : 行頭と行末の余計な空白を削除
    # 3. awk : 既に出現した行をスキップ（時系列を維持）
    # shellcheck disable=SC2153 # LBUFFER は zle が用意する変数
    BUFFER=$(history -n -r 1 | \
             sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' | \
             awk '!a[$0]++' | \
             fzf --query "$LBUFFER" --reverse)
    # shellcheck disable=SC2034 # CURSOR は zle が読む
    CURSOR=$#BUFFER
    zle reset-prompt
}
zle -N fzf-select-history
bindkey '^r' fzf-select-history

function memo () {
    vim --cmd 'cd ~/memos' ~/memos/"$(memof "$1")"
}

function memos () {
    vim --cmd 'cd ~/memos' ~/memos/
}

function memof () {
    echo "$(date +%F)${1:+-$1}.md"
}

function sshdockercontainer() {
  docker ps --quiet
  docker exec -it "$(docker ps --format "{{.Names}}" | fzf)" bash
}

alias sdc=sshdockercontainer


# @args: $branch -- target branch name when show diff
# @depended: [git, fzf, vimdiff]
function git-select() {
  branch=$1
  file="$(git diff ${branch:+"$branch"} --name-only | sort | fzf)"
  git difftool -t vimdiff ${branch:+"$branch"} -- ${file:+"$file"}
}
