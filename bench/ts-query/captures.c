#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tree_sitter/api.h"
const TSLanguage *tree_sitter_elixir(void);
static char*rd(const char*p,long*n){FILE*f=fopen(p,"rb");fseek(f,0,SEEK_END);*n=ftell(f);rewind(f);char*s=malloc(*n+1);fread(s,1,*n,f);s[*n]=0;fclose(f);return s;}
int main(int c,char**v){long qn;char*qs=rd(v[1],&qn);uint32_t o;TSQueryError e;const TSLanguage*l=tree_sitter_elixir();
TSQuery*q=ts_query_new(l,qs,qn,&o,&e);TSParser*p=ts_parser_new();ts_parser_set_language(p,l);
for(int i=2;i<c;i++){long n;char*s=rd(v[i],&n);TSTree*t=ts_parser_parse_string(p,NULL,s,n);TSQueryCursor*qc=ts_query_cursor_new();
ts_query_cursor_exec(qc,q,ts_tree_root_node(t));TSQueryMatch m;while(ts_query_cursor_next_match(qc,&m)){for(int k=0;k<m.capture_count;k++){TSNode nd=m.captures[k].node;printf("%d %u %u %u\n",m.pattern_index,m.captures[k].index,ts_node_start_byte(nd),ts_node_end_byte(nd));}}
ts_query_cursor_delete(qc);ts_tree_delete(t);free(s);}return 0;}
