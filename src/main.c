#include <stdio.h>
#include <stdlib.h>
#include <getopt.h>
#include "tree.h"
#define _GNU_SOURCE

extern int yyparse(void);
extern Node *racine;
extern int LEXICAL_ERROR;
extern int SYNTAX_ERROR;

void help(char *name_prog) {
	printf("To use prog: %s [OPTIONS]\n", name_prog);
	printf(" -t, --tree 	Print the abstract tree on the output\n");
	printf(" -h, --help		Print this help\n");
}

int main(int argc, char **argv) {
	int TREE = 0;
	int c;

	struct option options[] = {
		{"tree", 0, NULL, 't'},
		{"help", 0, NULL, 'h'},
		{0, 0, 0, 0}
	};

	while ((c = getopt_long(argc, argv, "th", options, NULL)) != -1) {
		switch (c) {
			case 't':
				TREE = 1;
				break;
			case 'h':
				help(argv[0]);
				return 0;
			case '?':
				fprintf(stderr, "Unknow option\n");
				help(argv[0]);
				return 2;
			default:
				help(argv[0]);
				return 2;
		}
	}
	
	if (optind < argc) {
		help(argv[0]);
		return 2;
	}
	
	int res_yyparse = yyparse();

	if (LEXICAL_ERROR || SYNTAX_ERROR) {
		return 1;
	}
	

	if (res_yyparse == 0) {
		if (TREE && racine) {
			printTree(racine);
		}
		return 0;
	} else {
		return 1;
	}
	
}
