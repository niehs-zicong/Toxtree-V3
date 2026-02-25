                                  Toxtree README
Toxtree headless cmd example
1. Show all models names.
./run_models.sh -h

2. Run all models for input csv
./run_models.sh input/data-3.csv
./run_models.sh input/all.csv
./run_models.sh input/splitFiles/08.csv protein sicret smartcyp verhaar

3. Run selected models for input csv
./run_models.sh test/data-3.csv cramer cramer3 eye

4.
docker build -t toxtree-runner .


5. docker run -it --rm \
  -v /Users/wangz35/Documents/toxtree/toxtree/resultJeremy:/app/output \
  toxtree-runner
