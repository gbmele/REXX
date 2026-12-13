% DAILY REQUIREMENTS    WHEN ROSTER[doc,day,shift] NOT FULLY DONE THE REQUIREMENTS <=1
% at line 65
include "globals.mzn" ;             
include "ALLOCATIONS.mzn" ;       
include "ALLOCATIONS_MH.mzn" ;       

%include "ALLOCATIONS_SIC.mzn"; 


int: DAYS = @rosterdays@ ; 
enum shifts =   {o,a,p,c,l,s,i,perl,al,cl,lsl,mat,pat,lwop,sab,phnw,apo ,x ,oc,u,ua,up,ap,ao,po,co,apoc,aco}; 

@enum_docs@

array[docs,1..DAYS,shifts] of var bool: roster ; 

%% this is the key -- it sets all the other shifts not declared by me  to be false
constraint forall(d in docs, day in 1..DAYS)(       
   sum(sh in shifts)(bool2int(roster[d,day,sh])) = 1 ); 

array[docs] of var int: target_s;    

array[docs] of var int: target_i;    

array[docs] of var int: target_oc;    

    

array[docs] of var int: min_s;    

array[docs] of var int: min_i;    

array[docs] of var int: min_oc;    

array[docs,1..DAYS] of var bool: ssu;    

array[docs,1..DAYS] of var bool: inc;    

array[docs,1..DAYS] of var bool: occ;    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% ROLE MUST MATCH UNDERLYING SHIFTS    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

constraint forall(d in docs, day in 1..DAYS)(    

  ssu[d,day] -> roster[d,day,a] = 1);    

constraint forall(d in docs, day in 1..DAYS)(    

  inc[d,day] -> roster[d,day,a] = 1 );    

     

constraint forall(d in docs, day in 1..DAYS)(    

  occ[d,day] -> roster[d,day,p] = 1);    

     

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% DAILY REQUIREMENTS    % DAILY REQUIREMENTS    WHEN ROSTER[doc,day,shift] NOT FULLY DONE THE REQUIREMENTS <=1

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

constraint forall(day in 1..DAYS)(    
sum(d in docs)(bool2int(ssu[d,day])) = 1    
);    

constraint forall(day in 1..DAYS)(    
sum(d in docs)(bool2int(inc[d,day])) = 1    
);    

constraint forall(day in 1..DAYS)(    
sum(d in docs)(bool2int(occ[d,day])) = 1  
);    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% S AND I CANNOT BE THE SAME PERSON    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

     

constraint forall(d in docs, day in 1..DAYS)(    

bool2int(ssu[d,day]) +    

bool2int(inc[d,day]) <= 1    

);    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% COUNT ASSIGNMENTS PER DOCTOR    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

array[docs] of var int: n_s;    

array[docs] of var int: n_i;    

array[docs] of var int: n_oc;    

     

constraint forall(d in docs)(    

n_s[d] =    

sum(day in 1..DAYS)(bool2int(ssu[d,day]))    

);    

     

constraint forall(d in docs)(    

n_i[d] =    

sum(day in 1..DAYS)(bool2int(inc[d,day]))    

);    

     

constraint forall(d in docs)(    

n_oc[d] =    

sum(day in 1..DAYS)(bool2int(occ[d,day]))    

);    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% TARGETS    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

constraint forall(d in docs)(    

n_s[d] <= target_s[d] /\ n_s[d] >= min_s[d] );    

constraint forall(d in docs)(    

n_i[d] <= target_i[d] /\ n_i[d] >=min_i[d] );   

constraint forall(d in docs)(    

n_oc[d] <= target_oc[d]  /\ n_oc[d] >=min_oc[d] ); 


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% NO MORE THAN ONE OC IN ANY min_oc_gap DAY WINDOW    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

     

int: min_oc_gap=9;    

constraint    

forall(d in docs, day in 1..DAYS-min_oc_gap+1)(    

sum(k in day..day+min_oc_gap-1)(    

bool2int(occ[d,k])    

) <= 1    

);    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% NO MORE THAN ONE INC IN ANY min_inc_gap DAY WINDOW    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

     

int: min_inc_gap=2;    

constraint    

forall(d in docs, day in 1..DAYS-min_inc_gap+1)(    

sum(k in day..day+min_inc_gap-1)(    

bool2int(inc[d,k])    

) <= 1    

);    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

% NO MORE THAN ONE SSU IN ANY min_ssu_gap DAY WINDOW    

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    

     

int: min_ssu_gap=2;    

constraint    

forall(d in docs, day in 1..DAYS-min_ssu_gap+1)(    

sum(k in day..day+min_ssu_gap-1)(    

bool2int(ssu[d,k])    

) <= 1    

);    

output["\nSSU\n"];  

output [  

show([d | d in docs where fix(ssu[d,day]) = true]) ++"," | day in 1..DAYS ]; 

output["\n\n"];  

output["\nINCHARGE\n"];  

output [  

show([d | d in docs where fix(inc[d,day]) = true]) ++"," | day in 1..DAYS ]; 

output["\n\n"];  

output["\nONCALL\n"];  

output [  

show([d | d in docs where fix(occ[d,day]) = true]) ++"," | day in 1..DAYS ]; 

output["\n\n"];  

% print roster
output [ 
  show(d) ++ "," ++    

  concat([     

  show(sh) ++ ","    

  | day in 1..DAYS,    

  sh in shifts    

  where fix(roster[d,day,sh])])++ "\n"| d in docs]; 

%% SIC COUNTS
output [     
  show(d)     
  ++ " \t\tS = " ++ show(n_s[d])     
  ++ " \tI = " ++ show(n_i[d])     
  ++ " \tOC = " ++ show(n_oc[d])     
  ++ "\n"     
  | d in docs       
  ];     

predicate set_SIC(docs:doc,int:minS,int:S,int:minI,int:I,int:OC_min,int:OC_max)= 
  (min_s[doc]=minS /\ target_s[doc]= S /\ min_i[doc]=minI /\ target_i[doc] = I /\ min_oc[doc]=OC_min /\ target_oc[doc]=OC_max); 


@sic_docs@

@constraint_roster@

