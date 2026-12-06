%macro jnr_do_over(
    arrayName=nams vals
   ,code=%str(x="?";y="#";output;)
   ,between=' '
   )/des="Dynamic code iterating over macro code fragments";
 
 %let __fyl=%qsysfunc(pathname(work))/_tmp.txt;
 /*--- to avoid quoting problems write the superq value of the macro code to text file ---*/ 
 %macro write_mvar(mvar);
  %local rc fid fref flat;
  %let fref = _outf;
  %let flat = %qsysfunc(prxchange(s/\s+/ /,-1,%superq(mvar)));

  %let rc  = %sysfunc(filename(fref, &__fyl));
  %let fid = %sysfunc(fopen(&fref, o, 32756, v));

  %if &fid > 0 %then %do;
    %let rc = %sysfunc(fput(&fid, %superq(flat)));
    %let rc = %sysfunc(fwrite(&fid));
    %let rc = %sysfunc(fclose(&fid));
  %end;
  %else %put ERROR: %sysfunc(sysmsg());

  %let rc = %sysfunc(filename(fref));
 %mend write_mvar;

 %write_mvar(&code);
 
 /*--- if two arrays then scan for each array      ---*/
 %if %sysfunc(countw(&arrayName))=2 %then %do;
    %let arraynamea=%scan(&arrayname,1);
    %let arraynameb=%scan(&arrayname,2);
 %end;
 %else %do;
    %let arraynamea=%scan(&arrayname,1);
    %let arraynameb=%scan(&arrayname,1);
 %end;

 /*--- substitue for ? and # the array cell values ---*/
 %let rc=%sysfunc(dosubl(
   %global codex %str(;)
   data work._null_ %str(;)
      length code codex $32756 %str(;)
      infile "&__fyl" lrecl=32756 recfm=v %str(;)
      input codez $32756. %str(;)       
      codex='' %str(;)
      /*--- cycle through the arrays substituting cell values for ? and # ---*/
      do i=1 to &&&arraynamea.n %str(;)
        code=tranwrd(codez,"?",symget(cats("&arraynamea",i))) %str(;)
        code=tranwrd(code,"#",symget(cats("&arraynameb",i))) %str(;)
        codex=cats(codex,code) %str(;)
        if i ne &&&arraynamea.n then codex=cats(codex,&between) %str(;)
        put codex= %str(;)
     end %str(;)
    call symputx("codex",codex,"G") %str(;)
  run %str(;)
  ));
  
  %put &=codex;
  &codex

%mend jnr_do_over;
