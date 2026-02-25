OUT=/Users/wangz35/Documents/toxtree/toxtree/resultJeremy

for i in $(seq -w 8 8); do
  docker run -d --rm -t \
    --name "toxtree_${i}" \
    -v "${OUT}:/app/output" \
    toxtree-runner
done
