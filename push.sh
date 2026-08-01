for remote in $(git remote); do
  echo "========================================================================";
  echo "Pushing to $remote";
  git push $remote;
done
