CC = gcc
CFLAGS = -Wall -g -Isrc -Iobj
LDFLAGS = -Wall -lfl

PARS = tpcas
LEX = tpcas
TREE_C = src/tree.c
TREE_H = src/tree.h

SRC = src
OBJ = obj
BIN = bin
TEST = test

$(BIN)/$(PARS): $(OBJ)/$(PARS).o $(OBJ)/lex.yy.o $(OBJ)/tree.o $(OBJ)/main.o # Au pire on fait direct $(OBJ)/*.o ds les dep
	$(CC) -o $@ $^ $(LDFLAGS)

$(OBJ)/$(PARS).o: $(OBJ)/$(PARS).tab.c
	$(CC) -o $@ -c $< $(CFLAGS)

$(OBJ)/$(PARS).tab.c $(OBJ)/$(PARS).tab.h: $(SRC)/$(PARS).y
	bison -d -o $(OBJ)/$(PARS).tab.c $(SRC)/$(PARS).y

$(OBJ)/lex.yy.c: $(SRC)/$(LEX).lex $(OBJ)/$(PARS).tab.h
	flex -o $(OBJ)/lex.yy.c $(SRC)/$(LEX).lex

$(OBJ)/lex.yy.o: $(OBJ)/lex.yy.c $(OBJ)/$(PARS).tab.h
	$(CC) -o $@ -c $< $(CFLAGS)

$(OBJ)/tree.o: $(SRC)/tree.c $(SRC)/tree.h
	$(CC) -o $@ -c $< $(CFLAGS)

$(OBJ)/main.o: $(SRC)/main.c $(SRC)/tree.h
	$(CC) -o $@ -c $< $(CFLAGS)

clean:
	rm -f $(BIN)/$(PARS) $(OBJ)/* $(OBJ)/$(PARS).tab.c $(OBJ)/$(PARS).tab.h
