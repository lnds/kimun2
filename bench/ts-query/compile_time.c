#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/resource.h>
#include "tree_sitter/api.h"
const TSLanguage *tree_sitter_elixir(void);
const TSLanguage *tree_sitter_rust(void);
const TSLanguage *tree_sitter_kaikai(void);
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec*1e3+t.tv_nsec/1e6;}
int main(int argc,char**argv){
  const TSLanguage*l=!strcmp(argv[1],"elixir")?tree_sitter_elixir():!strcmp(argv[1],"rust")?tree_sitter_rust():tree_sitter_kaikai();
  FILE*f=fopen(argv[2],"rb");fseek(f,0,SEEK_END);long n=ftell(f);rewind(f);char*s=malloc(n+1);fread(s,1,n,f);s[n]=0;
  uint32_t off;TSQueryError e;double t=now();TSQuery*q=ts_query_new(l,s,n,&off,&e);double d=now()-t;
  struct rusage ru;getrusage(RUSAGE_SELF,&ru);
  printf("%8.2f ms  rss %6.1f MB  err=%d\n",d,ru.ru_maxrss/1048576.0,e);
  if(q)ts_query_delete(q);return 0;}
