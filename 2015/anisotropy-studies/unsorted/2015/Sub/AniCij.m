function Cij = AniCij(Cij0,cases,percent)
A=Cij0(1,1);
C=Cij0(3,3);
G=Cij0(2,3);
H=Cij0(1,2);
L=Cij0(4,4);
N=Cij0(6,6);
% 1 - L; 2 - C; 3 - G; 4 - A; 5 - N
for ic=1:length(cases)
    caseN=cases(ic);
    per=percent(ic)/100;
    switch caseN
        case 1
            L=L+L*per;
        case 2
            C=C+C*per;
            if C<0;C=0;end
            if A*C<(G^2);G=sqrt(C);end
        case 3
            G=G+G*per;
            if C<0;C=0;end
            if A*C<(G^2);C=G^2;end
        case 4
            A=A+A*per;
            if A<0;A=0;end
            if A-H<0;H=A;end
            if A*C<(G^2);G=(A*C)^2;end
        case 5
            N=N+N*per;
            H=A-2*N;
            if A<H;A=H;end
    end
end
Cij=[...
    A H G 0 0 0;...
    H A G 0 0 0;...
    G G C 0 0 0;...
    0 0 0 L 0 0;...
    0 0 0 0 L 0;
    0 0 0 0 0 N];
end