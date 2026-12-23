
dx = 1;
RCirc_1=(dx*25.5)^2;
RCirc_2=(dx*50.5)^2;
RCirc_3=(dx*100.5)^2;
RCirc_4=(dx*150.5)^2;
RCirc_5=(dx*200.5)^2;

l=0;
ll=0;
lll=0;
llll=0;
lllll=0;

k_fr = 1500/2;
j_fr = 1500/2;
D = cell(1,1);
for k=1:k_fr
    for j=j_fr:-1:1
        
        
        RCirc_L=(x1(j,k)-x1(j_fr,k_fr))^2+(y1(j,k)-y1(j_fr,k_fr))^2;
        
        
        if(k<k_fr)
            if(j<j_fr)
                RCirc_M=(x1(j-1,k-1)-x2(j_fr,k_fr))^2+...
                    +          (y1(j-1,k-1)-y2(j_fr,k_fr))^2;
            elseif (j>j_fr)
                RCirc_M=(x1(j+1,k-1)-x2(j_fr,k_fr))^2+...
                    +          (y1(j+1,k-1)-y2(j_fr,k_fr))^2;
            else
                RCirc_M=(x1(j,k-1)-x2(j_fr,k_fr))^2+...
                    +          (y1(j,k-1)-y2(j_fr,k_fr))^2;
            end
        elseif(k>k_fr)
            if(j<j_fr)
                RCirc_M=(x1(j-1,k+1)-x2(j_fr,k_fr))^2+...
                    +          (y1(j-1,k+1)-y2(j_fr,k_fr))^2;
            elseif (j>j_fr)
                RCirc_M=(x1(j+1,k+1)-x2(j_fr,k_fr))^2+...
                +          (y1(j+1,k+1)-y2(j_fr,k_fr))^2;
            else
                RCirc_M=(x1(j,k+1)-x2(j_fr,k_fr))^2+...
                    +          (y1(j,k+1)-y2(j_fr,k_fr))^2;
            end
        else
            if(j<j_fr)
                RCirc_M=(x2(j-1,k)-x2(j_fr,k_fr))^2+...
                    +          (y2(j-1,k)-y2(j_fr,k_fr))^2;
            elseif (j>j_fr)
                RCirc_M=(x2(j+1,k)-x2(j_fr,k_fr))^2+...
                    +          (y2(j+1,k)-y2(j_fr,k_fr))^2;
            else
                RCirc_M=(x2(j,k)-x2(j_fr,k_fr))^2+...
                    +          (y2(j,k)-y2(j_fr,k_fr))^2;
            end
            
        end
        
        if(RCirc_L<=RCirc_1)
            if(RCirc_M>RCirc_1)
                l=l+1;
                lj1(l)=j;
                lk1(l)=k;
                
                D = [D; {'l',l,j,k,RCirc_L,RCirc_M,RCirc_1}];
                %write(90,*) 'l',l,j,k,RCirc_L,RCirc_M,RCirc_1
                
            end
        end
        
        
        if(RCirc_L<=RCirc_2)
            if(RCirc_M>RCirc_2)
                ll=ll+1;
                lj2(ll)=j;
                lk2(ll)=k;
                
                %write(90,*) 'll',ll,j,k,RCirc_L,RCirc_M,RCirc_2
                D = [D; {'ll',ll,j,k,RCirc_L,RCirc_M,RCirc_2}];
            end
        end
        
        
        if(RCirc_L<=RCirc_3)
            if(RCirc_M>RCirc_3)
                lll=lll+1;
                lj3(lll)=j;
                lk3(lll)=k;
                D = [D; {'lll',lll,j,k,RCirc_L,RCirc_M,RCirc_3}];
                %write(90,*) 'lll',lll,j,k,RCirc_L,RCirc_M,RCirc_3
                
            end
        end
        
        if(RCirc_L<=RCirc_4)
            if(RCirc_M>RCirc_4)
                llll=llll+1;
                lj4(llll)=j;
                lk4(llll)=k;
                
                D = [D; {'llll',llll,j,k,RCirc_L,RCirc_M,RCirc_4}];
                %write(90,*) 'llll',llll,j,k,RCirc_L,RCirc_M,RCirc_4
                
            end
        end
        
        if(RCirc_L<=RCirc_5)
            if(RCirc_M>RCirc_5)
                lllll=lllll+1;
                lj5(lllll)=j;
                lk5(lllll)=k;
                
                D = [D; {'lllll',lllll,j,k,RCirc_L,RCirc_M,RCirc_5}];
                %write(90,*) 'lllll',lllll,j,k,RCirc_L,RCirc_M,RCirc_5
                
            end
        end
        
    end
end