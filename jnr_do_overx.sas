%macro jnr_do_overx(arrayName=, code=, between=' ');

  %local a b i n out piece sep;
  %let a = %scan(&arrayName,1);
  %let b = %scan(&arrayName,%sysfunc(min(2,%sysfunc(countw(&arrayName)))));
  %let sep = %qsysfunc(dequote(&between));
  %let n = &&&a.n;

  %do i = 1 %to &n;
    %let piece = %qsysfunc(tranwrd(
                   %qsysfunc(tranwrd(%superq(code),?,&&&a&i)),#,&&&b&i));
    %if &i = 1 %then %let out = &piece;
    %else %let out = &out&sep&piece;
  %end;
  %unquote(&out)
%mend jnr_do_overx;
