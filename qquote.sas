%macro qquote(txt)/des="quote a macro string with embedded single and double quotes";
   %local q1 q2;
   %let q1 = %qsysfunc(translate(&txt, %str(%"%'), %str(%"%')));
   %let q2 = %qsysfunc(translate(%qsysfunc(quote(&q1)), %str(%"%'), %str(%"%')));
   %unquote(&q2)
%mend qquote;
