alias cp="cp -i"     # confirm before overwriting
alias vi="vim"
alias watch="watch " # expand aliases in the watched command
alias g="git"
alias dotfiles="cd $DOTFILES"

update() {
  brew update && brew upgrade && brew cleanup
  omz update
}
