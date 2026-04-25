//------------------------------------------------------------------------------
//  Copyright (c) 2011-2023 Anlogic, Inc.
//  All Right Reserved.
//------------------------------------------------------------------------------

////////////////////////////////////////////////////////////////////////////////
//
//  Vendor      : Anlogic
//  Version     : 0.1
//  Description : Anlogic Functional Simulation Model for Logical IP
//                DR1_LOGIC_IDDR
//                DR1_LOGIC_ODDR
//                DR1_LOGIC_IDDRx2
//                DR1_LOGIC_IDDRx2l
//                DR1_LOGIC_ODDRx2
//                DR1_LOGIC_ODDRx2l
//  Filename    : dr1_logic_io.v
//
////////////////////////////////////////////////////////////////////////////////
//
//  Revision    :
//  2023-2-01 - 0.1 - GS.JI - Initial version.
//
///////////////////////////////////////////////////////////////////////////////
`timescale 1 ps / 1 ps

module DR1_LOGIC_IDDR (
        q1,
        q0,
        clk,
        d,
        rst
);
output           q1;            //  [Template:1 bit negedge data output.]
output           q0;            //  [Template:1 bit posedge data output.]

input            clk;           //  [Template:Sampling clock.]
input            d;             //  [Template:DDR data entered on I/O.]
input            rst;           //  [Template:Reset signal,high active.]

parameter ASYNCRST      = "ENABLE";     //  "ENABLE", "DISABLE".    [Template:Asynchronous reset.]
parameter PIPEMODE      = "PIPED";      //  "PIPED", "NONE".        [Template:q0, q1 data alignment mode.]

`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "Anlogic"
`pragma protect encrypt_agent_info = "Anlogic Encryption Tool anlogic_2019"
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
GD0oqvp3a7PkNqQ7p9ex+jGULQK6dLEaQJj1n60YpWjJE5ILhu3rDH8vN3sT31oL
zWXSJT/wY/u4dgN1jPTuhM3nJzaJKou+ElkXaxuswlKL97IxuWesVgeYVmCD0bx4
KVr1cCbgahFirQ2tr/rJFtqDHFf/APzF2dBc1gUC3r0=
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
QUoDnEdFkysttmG5XemkQnDkiyamy0MxTxT5tTq8rzR/fAxYNlX7c68u6m1uFRWm
eWcQqnGhHRNbpCoTqOceqVYxfwCLbhIYvOC3lZey0E2/2ooyAumhtlmnUhECI9dY
29HT23wQcOojxIzv6Rv3u2QlcGkIe1TKER1zGBHPd48=
`pragma protect key_keyowner = "Cadence Design Systems.", key_keyname = "CDS_RSA_KEY_VER_1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
NZBaDYReuUSGHAZ2HzzfRXOwP66BOOgqCRsM1VufNvoMgXTyWO8mL9Vr817j/BE9
6Sgec6AfjkPlcd5Vw9Aj25yfDggu4i28r8/eNVreZadHZN6rq+AwirfCnviHHcdl
tkBZDMAysNbZEssEHkOpgcETUEFLZEnOdzkfUsFe6vWvplMKjpAuS81eHyRfHdAL
NQ01ucCHM7vd7qpyRcbBOE0FRGi0LLXVWWgDsT0r69Jyjaq2pFyVYwBUm97g9nh9
+JZ8A2qC3ETjnJtEHKwfRwb/qGhQfn0CU/RaRjiIgs+DQmxx5+QHrYWogbAZD5WU
1kYbqko1x7Ic1poUxl4YPQ==
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
HjdnwLHC0Vh95iOjgwmuklWrxksbV5Pf3Fme1ZTly5w5jfI4GROicpUzLKoZagQA
PiKN6hXEV69mqLhIHCKuFB4rKm6UTIh8111lVETrRD7AmuzgXKtN8gM47faoZRJJ
xBeQR7hdWeklyZNkFf9A5q5elvN/RCQPTaXVXJAOuEo=
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
G53Gv+eppwgaDi/LDgdf8znP+ywUEdYeO3G4Cyvc9ng3skpoR24uUm1ignn/mD3C
4OvpvJdWWA7rl7j+4p/2pnfxFCJuTTqtK2FQhrvyeeAMPcFsMypMhOmmCtkEz+Du
g8FRDyftqwb0QnGJFI3fwCLdp6GwO4gvJ8u/MlEdZHDyziZsANiWthpTZ6Jk2rlm
z6FgqCuvihTa4LVSzBCjTfzwxtv6V2blkqdf8fiiIKWlUwOblJgZDOwVIrpQlm3u
SDhGAJQjdVKOQTaQUqjZVZsLMINQB9tY++zamstD8pEZieGEaeCXhDgAYo6uKpX0
Aepnf1STm6zpuTyQzO/lTw==
`pragma protect key_keyowner = "Univista", key_keyname = "UV-ENC-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
v8Hm056IEintAsdftAZu5Bb0bn8B0L6qarGYw7cfWOL6vKgxyoMJ1ZiErigttVgW
iLfS18fv+WiKOzW9mskLFUkitManSEGwnM34XZWbamQ49lptkIUB/v7SJMPeyT4p
NN3zHKSyxuu6kBvNDunqJvH99luekzEiNfGD2pJmcHCSohOVD8b5Wj2JsV/3ICDm
s6L6uifDdRk5VMuF83Kg2fZoM44QojM3xETuQpqYnhkHVojMph09xt9w7Pcnu5M5
dra6UrX6iBkdgGkEaowF6l9c9S6/vkftZxz5FIxB1a3+LhCzi/jGgBMuaGr5abw3
3YTsQZmQRkcdKiMRU0KUtg==
`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 1008)
`pragma protect data_block
2Z/C6iZo28lFy04qhFDCep3gQmWiHdZo4zFwte1YsIKdFgTfZuPBHwZl2lI42Y2z
3b5RnhXj7ZWzJonAhifYjj/tc/zcNvuAa1KJacaWOTw47wtX+vha4uMyF+BD8QHh
EgQMDhKBaBY8+Yr93ldEa55ohi9vtqildpNLYcuJ1nWMsxKxOWlhkRw90hQYUMlZ
dxNznnMtZgvXsKj09PcnODa5EVCHuqLouLi22vEtlX69bK0NH4bYGcdcPmqV/7zl
/jf9JI94cisNCWBpmTqJdIA4zFgYOXstx01URorcMNc//OdP4SlS6pTFmco9Ql8m
H9x3vVuldHc79hyX9sKNHpcNRmLxvuaiAOqfOyIEmPs86eADmFYnPitGf3XvLGLG
HpLZK8k5e0twfGDO2YFXTeMQMzPKmvT5+6Qeo/ECtLkdEAUFNWFBIpi4SqRWClvm
cLTJRFQkjWdbinNhAHA/w5IdkDURcjQ/Ens23Bae8ZSU0lg+gvdw/dqEKsJ2q+Ii
FZpVem90byQvcCUs+DsacyOTxj3wTwSZH0mRmR3LZgu6SuYPQ/vI3kPh10Y/2QXv
P4yJ400BJF14Eobzx6eJYRs7L3RtqFja2v1OI8Cp1JPLMYUlktwYRDYgosVCwX9u
4YCS5dnS4iUuB6TqyO/Tizx48G6Aci55QIYKMYFS4g+SjW/ApBYGe0MnHe7ybz5b
lGp9aMXIKvu0plKC3yNi2PlrsFly4Z/atqy/85nvoh5cMf1Wf2jKF5Z8rgdH96OE
wEx9qYCwWDG0GXxNO1Kfr2+rWn+QDy5AUydIFRCfg0cu35D8vdk2Ucck6Rs4JQbY
3MQDYiRd1Cw1dCobBLVMFKJLcyQJB+FkZa3FrRB6+SCMmPULZKT7ZbRREjHVY6mx
q+tXlg6ql/8T6HXVoo0kypgF3EzoY2BY12HoCmNMYIqkNcJk9yTvA0vy0ZcRod5G
epnp6ZCm3Ga153Fi/2yrmZ7Us0XvgXKS9bkCgAq8TbZvAwcC5Gyw/l8IPnKxLPiG
xwQEvPPJadCfU/qYVoLkm81VBxrrb7hH9/dI1faiTF3jSZD8Ct5+MxQa0Oa1Z67y
CisqlMAGL/HlsFNzhud84pqZSJHdzcw/tatQcOc3eA3DWQdt2nNZTBRYe8OneiQs
L56xOrXzY8GeODB+1vDSe0nC8lVpAOuDkttLnMw9O9+hK4LM3xlChl44jWViC4dE
VHG2gUH5yvcdwFY4/lAHRQpx7JA74tPr0ZwdRQ8yF7nuJ+khSc+g+cQrwIDrsuwW
sNKAYEcFAGTHRCVmqgFm4whhA+LYz2/pukgZ8iM1tdiSd5ULPD5Cx/VmYDVzgHnt
`pragma protect end_protected
endmodule

//--------------------------------------------------------------------
// Verilog HDL for "DR1_LOGIC_ODDR", "functional"
//--------------------------------------------------------------------
`timescale 1 ps / 1 ps

module DR1_LOGIC_ODDR (
        q,
        clk,
        d1,
        d0,
        rst
);
output           q;           //  [Template:1 bit DDR edge output data.]

input            clk;         //  [Template:Synchronous clock.]
input            d1;          //  [Template:1 bit negedge input data.]
input            d0;          //  [Template:1 bit posedge input data.]
input            rst;         //  [Template:Reset,high active.]

parameter ASYNCRST      = "ENABLE";     // "ENABLE", "DISABLE". [Template:Asynchronous reset enable.]

`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "Anlogic"
`pragma protect encrypt_agent_info = "Anlogic Encryption Tool anlogic_2019"
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
D6Pi5IBIqXue5p4ewF2X3qXLcDefN/+sVAprTNfTaOU+oUM+Od+X+jt2xLJ4vj96
ONbcHeQyorygey9g5rqxj8y/uP2w7V6LAl4Ju3AKrztio0oSmJ4P+kXWPmCbquE2
wsA3bvoBndZJVAQoKe3dA4L3HB+Ewg+lRlC+Ut6PnqE=
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
L9GU8c5TwhUUkZ3wffYyRtqaqeBuMYBSEPM+nNTJNZXz4P8Ydu2aKLhZZIJYKSN/
CeAyHWyESROCZjnBJgxlIsv6BsDXXfdQqDY7k0iUye/QIPA8UkRnGSqXSdRhDXgG
dx6I3utP5c55THzVID3C0I5DyMvLjRaJ9KXUv98DcEA=
`pragma protect key_keyowner = "Cadence Design Systems.", key_keyname = "CDS_RSA_KEY_VER_1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
SqtIpDGe2opqjBuAbHX8wF4SUtMaRAE31y/GJuQbzuqsiK1qZGFhPulbMzRmlFj0
iqIVRCzbXGnDF1L855OJwEn8edImD9nWMYTK41mTaB9PEdK5ohZ4T8fu04guCiCZ
OTVr/MY0xvckZb4nZPOFtGJ1Ak6eTF7iwreDpb/nhXlZhH59s3MYc+7BpmsjQKsh
4pb+1HT7Ma0TjRxZulzjAPwOKz3+a5l9IYwGgymn0TC73tCO4Y37KCEUVR1wW+Y+
pelsclk6mE2CxeRvNd1PPIP6S2YVeEMe+joyhO95DXtOAqKvxKqFjMC3UzmQgS8P
bYTMhSqH3e6t4FAEcbhbyA==
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
nsIB9QM91QQNZOf/oP49aregn5S3KnFIF7DUg9dDJydBd/BhnIisiQkL381eqhpN
UcCrWYEJtMCyHu2q3HnC+NroiXaC1NA2MBMbNdY2qlWn5YxSk54/hDtGDoXT1h+E
YMkjZjfBkL8yTvku4hIVOHeT5oYz0i8dfTKude6I/vM=
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
KOaAswSxcPczxbZDdLb0Az+zRT7uvBsds5I8iaFa2q4THlT5jU7Fw4nsj3ulXVfs
TmoQMQg0Kk4vL0tc3iH2CV/oVULxNyU58TqRlWlSNSZUz4atCPseKtydbruBHulI
l5JxD5uZjtCcQwOgFlgUrcZ9dddtzjdgmNNLQYKaxBe0jWUd4tORHFxMH0MnQhHg
ZxRP4LkYU457Gu/k+qLCieOnrdYrai/+ieRNFhNGC0D3Yf1wIXNfFqosKzoEpa1l
H7G4d/exnic5+h1OQ7TPZ6Kw8yKXw/o2b3Mi+Fa4gXH+EhN6Qf2+IWMTCY6zmB0X
G7L1pWBVE4S9s6GDrqB55Q==
`pragma protect key_keyowner = "Univista", key_keyname = "UV-ENC-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
gIWqRdGibtshdt3gtyXW/cy46dy3e4B1gl/hEleQaAcdE+bMWyzmPf7hUNwAQkcB
qoliRRhaeE6PIL3nYvGpavOBFo6US1jy+h0tB3aXJScplzQhZdUDGey6q233obcV
dWPdBQKJwPRTHXO05CfdZ2mdiIZM9RLzAtyyN82h8bAiwN/zr+sdUHPdyZ6H4TtF
3NyqktLbSxuqN8PcZmqIXG+JP/KWFtIywgCV7V0FxWUCgHOJgjicpfjs3OFnXYGF
4fhduVAaoltWk18QFGgG4563ovec48dv5g79y8o4wz9YqgvSoH+IyQw5NZ1yCCzx
U46rRp54sKVGx4FBjuN0XQ==
`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 960)
`pragma protect data_block
LKq3wn1nf2n6zd7+7toKuzr5ZVvAz/hL2pPio+3yxLB3KCDfPUqJxt+XM6DAn70K
1QmgZ8U92EuivadimNNxIjL3TAmB+aKV5e7hIxvWDiuVA0OS3iQxQ4qJ/883Ql5K
qH6hNc8VpGAMN3CEV03NduibPryXS1SEoJtWc8FxlS/N8zqxA59pE1vOt8eckd+y
q1IKcgYsvISpXF1i9gRGcX1Cbf4iwloa0wvAQEj+T4iIWex6ASOEHjuMfcTzC/xy
hz8gYIATjocPfRA1AhuTClkdutGPY1I8TurKsz/Zsb2fm+NtRQ49X0I2WP1r7y7r
PK0OVbGC/NM+85r0ELpQZAd5IaIXVj010dM2ImO3byCJlwLtLu2kw2ixFnjfx5C8
e7WHvLiNbKKzfwfkoX2GsV8JEbq0Uykn2yYJji0RyD3tmJa75MOD58CrPrBmaFEi
eXtFZEON7j3SWrmdvgT79KvqtsSXSFbSfU2xmbLzni/7Fz7ucauLreupbeCT7oOy
cbJupovQyYxQSfKoOraotBritZjqWe+dfSLRFev765RLDErx9LmkkdsWGXIq6yk/
yzrhGP0XrpbZFZE+fqlT+9LKnyJYEbMj8azStt4JfARfAbinhVnhtFJR9Xs28ndI
FVvTWOLG51owxpUQW8wZ0RU4qG8P0j+i8oCPNtjh0MV8jgfz6PCq1+rvxNSGieNw
ZDo43/kepaxvTPL1orlDxoaanAJI1kdJqDn5ano7nyD0n+OYDitMsmv8cO+I+Y6h
UO3U6asAfBnZX3u81gg9wM1mkwDbbdtSbJs9GccKYM6DNeL+utteSG37aP6r2XGM
YKPurU9zeWb2BaCKc7yCfMS2eEj1Fd6aFG5rO6qkY9JtVtVgqcaWGlCcqXT7nz7g
B6j0l76xK3nH5B5ISGJ9ReLZEpDgBuZyw09F9n/bOnczGqYrLaj+0Fv3Avncv301
YaNL3WLBSF72RiSJtAjMFUnv6+PKmU2qZSR7OVH5Li8mTLW59IKEBdFPZrRY3AaI
KB370rlFGrVCuzQTwjgL8Ua8/gdnh9C/5tPZryeUKVaESLEOu1F9aE1Qip4MEqB0
t9YRB1014F7HPhFn8aVXGoIBMpKU3nfsTQteCBkqXMS7QbaaFgLNS9dSmVJsTN9w
RU/MhfHKDOtbVCQhmEThvJz7OriGYLWy6/wP2G4icBKc1ILUMFSjJoQCNqvCv1J1
y/2/pKj0IiNAsGOjNBd9c5T6p4reorXunYOnKrNFLob6cc04yfYJNQvhQIaJP/ZX
`pragma protect end_protected
endmodule

//--------------------------------------------------------------------
// Verilog HDL for "DR1_LOGIC_IDDRx2", "functional"
//--------------------------------------------------------------------
`timescale 1 ps / 1 ps

module DR1_LOGIC_IDDRx2 (
        q3,
        q2,
        q1,
        q0,
        pclk,
        sclk,
        d,
        rst
);
output           q3;            //  [Template:The 3th bit of parallel output.]
output           q2;            //  [Template:The 2th bit of parallel output.]
output           q1;            //  [Template:The 1th bit of parallel output.]
output           q0;            //  [Template:The 0th bit of parallel output.]

input            pclk;          //  [Template:Clock input of 1/2 sclk.] 
input            sclk;          //  [Template:Clock input of 1/2 data rate.]
input            d;             //  [Template:Serial data input.]
input            rst;           //  [Template:Reset, high active.]

parameter ASYNCRST      = "ENABLE";        //  "ENABLE", "DISABLE". [Template:Asynchronous reset.]

`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "Anlogic"
`pragma protect encrypt_agent_info = "Anlogic Encryption Tool anlogic_2019"
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
hUqB7GQgTR9mX+T47CM2dIrmpOCFOK4tmUELif5a4VTyYpk0uzkPg7Opq/WRijvv
UucXPodN1h/HfsnOMWjgPTa1AQS7Xr7ljjjdhUSpQ58SVH3HiL2OPn6OJe5OAQs0
uc/9EZBbTpVmYyJ5yd+C3nLF6hfWKCpIF75veDetCXc=
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
t7DhuBs+pRgBrJtZ/3eIKdU/m6owYXpChZEEyZsfslpXRhfa7KE9yU37n6u0PyTM
fksywKjROJN/EeUcnYn92zyIBFm6YLuob4nPzOtjfFGYk9TuepK28GLdGsTPlQAY
WAQsCQ/lO6dt0tGX7Gmtg4gUoVFTLKQA4DuwvBXQGP4=
`pragma protect key_keyowner = "Cadence Design Systems.", key_keyname = "CDS_RSA_KEY_VER_1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
QKFCfnCR6yL/RGj5ZQbEFzLJ3ncQq1ETL6IUX+2SW1bLAS48qqbLBTNM9pU8r49C
caEDCLh5ZXOrTMqnpmfeIDxbLrDoMubAVAOdbnf4bkX1gZTDLhVziOUVA5KGlV4P
8e5bhrkBENPC7OR/1rKOgyz2Dpa3yPvNtTwa8pKZ4cNt2wajwbpD0TPkS0yFeV0J
b11R0bf3FpikWMa5jUqAFltE23UDA5og/xyzHRdZQS9e0mz1z1MpY2aTpj4nhlY0
ALcuxJmpeoUp88fCWh+AtaUYbWueW8rAXopatPsXBld1rP1p2MBLbAR8KUWON6/A
Qi0JebN5QMIdGUaKlmFOmQ==
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
F4R2uQ2s46w5NavyNCmZDd5KrJUcpMBD0R33mgHvJm5OpFVxtoxeRWa7U0HlkPGD
S4o9i55YVVK5G9miCCPZss9/C6BRtjEYpGIhqUdsK3TGiog6dQRd0+xkPP+OVRdT
XWSDGmsXYK+aEInDnXv89+qc0h/alK/pf3AnA88M1cc=
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
F/Q1MSpX5zbxJifvXmP+u+Ibu6CLXWnT4Lp/TTU1d8sVdWxsXCyX6SgN3SjukhBF
56uKT5reTxpuKW9xUxlsspjyMHJIpggr6qtOWuG0IDYNMeBJ4toJMwEP925HYO3o
mGEjQiRZ+x6RDyQ2dImGSsuA6DaSEsOE+5HDe2qg9G4pZqEmuGBPNFUa5rT/3ugN
ymzDAcIaLsM+6e2e9HvgbRs4cyuhGNYoHL/fpN9MsDfXAn8V8KlEjcRoaQhiyAg1
/zKWmPvsVZcUOl5IX5A9vLOB15pSL5F6yNaOcAEWto12cRJSWkoJ1V2FJd1NXXjf
D+DHNQ3ZOMR46bQDFIKHuA==
`pragma protect key_keyowner = "Univista", key_keyname = "UV-ENC-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
cbxvb88LGnEuZFOElYLMPWAhPa5tHeyAwImN33lwSvhfg8kbGZ8KSJcft9uE3oOg
g6c1hei1JNGkLwZCzkDlJVffgsvq5cVUa9AAsCbM7ch64KlwHe/M2tI2wJqeE6bU
QnRH3NNix5jE7KkP8wACOCr+NwDcvJFEK3RQLLyxNFU7htHZ9jG4gHBZkpRF4Uk+
t8+GFmKfBMjckBQDJStkf/d5M2BpKjSh5i2SZ6CyG2cfoADdH5Z19/rpfttG5Mfs
4hc+/FCzMRX2sRf/KI6b9aLcb+jm/hCjQiUhBSZ2khVppujU29hksLIOcL2brEVT
wD+oKvCpIMWVWeu9elLp3A==
`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 1344)
`pragma protect data_block
sw2xIBbfboezLaz5jb+0HY8YBxkJDfKGLRhbknpmetSiGDJ0mR1Av096umms5uTh
ruiXIzk3B+KHHZZp6dQtmIXf9SdsE2bbTwnfmYvz1hU+kQuRx50rTfJkMIxvY4IK
06OOuJZ90B1WTSBHgE9XGN+x9lL8u2b5XdIAuho4TL1rn8d7GS2M/TXKx9KVcHu+
p0gsXQedliH7JvI07rAOGup4CqQK2tekapcF4LOX6rvQTmyCMkTBqfJjsCVZL7ui
9fcYtJenjeY4BAYtR6cT3jqwHtVk7Fm+Lc4FXd1D8MwxDMiORHXOQD7/iyFp1ER9
FwVATl6tee/BNyFV8VOJo+6ByA9OVNZn69LyHgKnGLZCSekhmExf3Pmdpe4dgTop
6b5o72xV6Xj346t11DQP69+YshQGQJUzr6tn890CgBSSMdYpOkzTLKD8K/kf+JwO
vamEqpZgBYNKr2zPqHd0ewkL4eSp0eFlDP8te5bHMmt0U0u5/dhIEMRbXis+iV27
Fk+r1QJ8xA/cIrJkHKQ+DaUR+iyboq2JBFP3hbgqunKWcrQRfW1RA75KSmUDpqUh
rO1CeWulqTyQAvIlMucOagV8xi+ZND5KQZBxWRR49n9aIj/56RfIvQsU0NwS5YDC
NpeFoWiy4dtMWtIvaHkUoUbqpL+T8WROJNax48qXTTWgoLFW6B4n5DOb1rX/uT/F
zYp10fRP0QpucxpDmPAjOfLed8WghTwpzCs+CPjr6i40jXrvgV2zAyIcbDQ88tGG
tLiePp3LcBiimAfarxr/IQkVj842IwOqquF6J9jOhI0Lb5oHH5uo4HphAhoQM9kh
flq3tUTRPuV4k3DuFlzYh4C3+sZ3getjH/CA1pVBEQgg2sScBDuDKWCu28JZhF0j
ZSqkOuRXicdsLEwZ+U9z9eaDB+eqqB9jQIz3mYdgiU/pjZlRXCMPL8x802Uwohxe
Ga2xCRD4qjU5R0O6ps+7nyub3U6DdzM3gchIhHL2xVERFfapfSs/dVig3NsNL4N+
yEeDmXjlsy6zsv4WpPxiFHmEhZYp5irjm+yK3SWAew8spN+Gu9xT1hpI+sogdQ8x
RmKYd5/VtGCFGBfIWXulp+3yln/x2VQj0F5v4FKjx77tMm0m0cUaNjR5+HIvpmhA
44utRu2NU/Rd/1DiD9316V8adg/w/Oi9BM95YUC/rX810+bIegA72p0mExFcgsiL
7gJd6zhCw/Pna7gq3zMmQiC9ZXb3q0GIkGpWg3WC1kcOhTrzI0JKuQLwe3v6Jkwm
IgRdKDF4+fTVu5Tt0fJJ9X3HLD4Mn8KctUHmam1Y4pEGLKvkGUuekbd2iM96eR+z
PoYnR6L/4nChLReUdwpyqRGUHWBYr/vEyoXDTrVfmr5SbV9eVkXBkY694GzSXW1c
HazzVEiQ+ktw0xnQQSEtZqNcpq7Fsne1r3UBjuIl0GzrOpTU2nPyXeCzhpdn7XTb
B7pDAhQLwhLZusupykGqTw8Z0QOABMZk8ysGoOcMhrJk+yw2fmxd3WfL/YEZrgEK
4uY2PdfD0u/qF2Q3hlgXA33jkKpuLfW2zPMGhcx7AhzJsn9ZGnAMIqKLIGqSHwCo
hBuxRZkWMPEjjjX/6LlQ2OqjeKduQaX+yl37ZWxSB1wsDNLW+843RQ4tMkV+phEJ
TpVLiK4e3rPShmYOSHZsuuyk1JKXMJEM4vDax0msPZ7g30YtRBBInY0u4PsVkkDO
OoKnV+MRWwQc7kgfZo4Mv47iDmJoSgWrRzUHlwwU9jv40NoWn0g7IksezTDDv97h
`pragma protect end_protected

endmodule

//--------------------------------------------------------------------
// Verilog HDL for "DR1_LOGIC_IDDRx2l", "functional"
//--------------------------------------------------------------------
`timescale 1 ps / 1 ps

module DR1_LOGIC_IDDRx2l (
        q3,
        q2,
        q1,
        q0,
        sclk,
        d,
        rst
);
output           q3;           //  [Template:The 3th bit of parallel output.]
output           q2;           //  [Template:The 2th bit of parallel output.]
output           q1;           //  [Template:The 1th bit of parallel output.]
output           q0;           //  [Template:The 0th bit of parallel output.]

input            sclk;        //  [Template:Clock input of 1/2 data rate.]
input            d;           //  [Template:Serial data input.]
input            rst;         //  [Template:Reset, high active.]

parameter ASYNCRST      = "ENABLE";      //  "ENABLE", "DISABLE". [Template:Asynchronous reset.]

`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "Anlogic"
`pragma protect encrypt_agent_info = "Anlogic Encryption Tool anlogic_2019"
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
X3yRsmuopkrzxcsceBb8/WugvFADoBnJuRrzuatFpCszSgzEGulVbTFDqfWxi6Jn
K9YL0xxM4kK+UmED22FUxADvvy9lwv2g2gaIFwEv1Yx5k+uBwDGtmfR/ErFN4sum
ku+CNrxCLqXkAoyh/+E/zMfj1StOG/GIRbf+/p/qt1g=
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
hpV4+4UtBz7HtAbGZJMUeR71goADshkWB+4bNd06fC0pyJqAqQme+9VXYtqPqyO+
1LtcUq5THbFpQ0VKF1+nQSfIgTUqq2COFQz/iDiCIIWhOCyLznk7i//mg+Gc4qqz
3ebYuNRtmne4mmBIdTzvqofUPIDMHrPPyE06EwXqn58=
`pragma protect key_keyowner = "Cadence Design Systems.", key_keyname = "CDS_RSA_KEY_VER_1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
dTf+l115ykdWsGvN0G/jnzmiry9kuqORRhxFy1j8i0dSZATjTAFO0plROevrz+AF
ckzrJeHOKzSs4Pqrp7dzgR/I1Giyz5U7lsPogPLR6VDxfJjn13BK2aSenohT7Z9k
WGoQ4CuXnifz6E06pr+3jZyLIF3Vr+fRqBLE/jvM+jn9hCPVdsWymq9nED4+Dfah
IqMElH2H0ESYLnfJ1HyeM6Edw436cGx1GILAQ2NqLWaFGgBxT3FHQPHF3FM5vxDB
lOQl3S2v1+zhKKj41E6G8srpF0vabSBKPP3ER+DJRKsq/qYd364zdUVlA/umh0N8
sOPKZ2ulE5pQiXIhDtOdlQ==
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
F7JnuxhnKm3Msch/ZG8yGE7NGfs0DOvxXJemwX2ZdLVkYUMj3/J5xV1jWKRagyEs
OK/GMdWfN5K3WOgmGTQ3v+55EPrhPQ/KyE5AwUKtgFt5jL8uQGfhbQ90xgSIjN9D
MNASyMR1xN8BAVlCGfmpTamt55Pxu1lE1pELqLeuMZw=
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
oMACRyIxQVK8dFQ2uDdwlXe7KgkBxKdypk/mA1s9KX9xaq1lO6j8XLT12vpLIIMR
drcP8hyFSb829Wndj37kYFwF/+j1qcusbj6iKqqRtsx+K1nCYktlNnROuRNqdGwC
rgI08czhVK3N88axDiD7pBSbnhvmGKbLPIob7q2xNlmdxUOHaxmqN3ciElrbIZFC
Tuc3hyOhLriMV1GwB4RQd+RS/28bnSDs/koq+wOWuucScntnaCSR7O7keQJvCq4Y
G/TuatuswAy+KJSndcyF7CEM8SN2ZqQHuZ2B8yyNnfHojQSfD1T77Szyfz4xe9WO
oa4SSYuM4/oGW9bzYU6yJA==
`pragma protect key_keyowner = "Univista", key_keyname = "UV-ENC-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
KcVlEArlYrD4L4djHTcgJGSZDQIINoQcjvwG4LSX5d+bZ+5RkQw34MieGkRxwNf+
wXVSVLFU08AerbZ1Qn4WHgySDKYwgBpZiApWdFCcbwS2QBWATBtdfaFb6k2Cc1Ne
JbCA0pGJ0fjNufLKdxrzXXMiQuafPDEobIu99D6kNOd+mwov7Kxt+wzUfrfOq48h
I8s30JXMZ3ehmtvX3hT1vFEYHBK3bs4LIlmgBtmAEN1gVGiHMVFQN7q1GtbG3VlQ
hV9rvzjmO290VvbHS0cf1i2xVoA9pVJPb1ri9xt6XZsMEJmrHfWEXF0Z9MktedFf
tOzfnt60r8SyjflEaeAJVw==
`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 1552)
`pragma protect data_block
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
AmRvCa2TmkrjoSy2cEuO9w==
`pragma protect end_protected
endmodule

//--------------------------------------------------------------------
// Verilog HDL for "DR1_LOGIC_ODDRx2", "functional"
//--------------------------------------------------------------------
`timescale 1 ps / 1 ps

module DR1_LOGIC_ODDRx2 (
        q,
        pclk,
        sclk,
        d3,
        d2,
        d1,
        d0,
        rst
);
output           q;                //  [Template:Serial data output from IO.]

input            pclk;             //  [Template:Clock input of 1/2 sclk.] 
input            sclk;             //  [Template:Clock input of 1/2 data rate.]
input            d3;               //  [Template:3th bit parallel data.]
input            d2;               //  [Template:2th bit parallel data.]
input            d1;               //  [Template:1th bit parallel data.]
input            d0;               //  [Template:0th bit parallel data.]
input            rst;              //  [Template:Reset,high active.]

parameter ASYNCRST      = "ENABLE";       //  "ENABLE", "DISABLE". [Template:Asynchronous reset.]

`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "Anlogic"
`pragma protect encrypt_agent_info = "Anlogic Encryption Tool anlogic_2019"
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
bL3LPJ85ooW1B8JUVDO+HypPV6VY0vTOpZFjWA0wuB/na8DnKTWCo6uYQqjRmHlS
DBwADNiEaw6FSbLwIbRcHtswV/xMKIguNWwgOxi3qprxGPs7lAnLmWqjWXqoG2Cm
+IQffS4xlTdtCfGIs0xWnIyg15schIuhdGvPaupIdKg=
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
AHRmz4t53iPeEeRD/iawtwez63za4KUo89EEuKJTQAHaDKQ3YgzKfw8Sidm85GOO
dAqfFU6Ii9KEMeKxGsiljY4CQPHQGDysgnb8Styeu7WJAJ7pBjgeesk+7/Zx7zOu
MqS1ON3dLbIw9iY3/KjYbWK3a7FQdUvKQSyIlph4ybo=
`pragma protect key_keyowner = "Cadence Design Systems.", key_keyname = "CDS_RSA_KEY_VER_1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
e0qIjzeA6MocaAzRrv5bvw+K3FG/eFoL/tDy/xdwTh0JCNMpnGryZC0rUBJGXwtA
mVsXzZ/DuCl5dxvSvCfSIOsIyVVlUfbcQ6eq701tF8r3ypfTOZD47k8XCA97LlE0
vv36GkEWeD2nE41tMrNshRimbrqqS/nZFgL7H41Z4BUuUs8xj5louTkzVcpOJ0bz
mUOAUF81aW4QkmankaqX4dGaN/GBpLRU20KC3meY/6I2n4HFcEm5RGcxz2R5W03l
9Kda6wp1J6U/Nu3Nhu9EE90cY57HWsvykK1O1f2aa8HIg3zXoC37OQ+urLqUQiTj
OPXASzW395vgQlSmyP1AXA==
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
G8xd4U1LIwJAhkaG39Xu1h+Xy/mL00FMDh2js/GTcvrIiHCKxeRfLwc4xSdVMU4T
Hqs5DW+ed66B0dG3iCHbwXGOwWG6rtBsXYCAREWQzFEC6T9TCBUZHXcSHO4c+Ulz
VPAToQYdxP4n5FoORrjRh8Kt0rsMAjlyGZx4wIK4EcE=
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
T/tz7JL4MxP0VzC7aHQeM0bh9z7+W+D3Buf6mVPLluTSV19b+k1dtv+guj6lcYKG
TIgLEucSBqLvmSk10rjcKQkdmSwUKWBL6K856jl9XLV8cNX3vAtHH4grzqJd5HMY
s3IGwHQ3co6G0qxnLNSiwQbkC/AJK+7X+VHsaKZHAhXMqR5w5f+3n01ZHaNTNMun
M+Uan19zTI7vjKmQ4CjAF6fBAo7ENIwxcCJqbO3jUR49WTHUAQ3EPfgYn+7pbOTR
r6x1Npbwm3vHkCvAkmRa3slb28tbvXjLkIHnKw4EfdauSBfUX7HqDe3MwKBxPji5
PI5dL3NHHc1R8/wYMzxGNA==
`pragma protect key_keyowner = "Univista", key_keyname = "UV-ENC-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
Q4wJThKyJC9oeAg2wJ7heogHowPlrg6NeOuCbhoNxOIGaOTzR9O1vMThtHbohvw3
z2z2UaJRlLEtc/6BeDOaPFn01xXROhhJbFipHtAwgXReaLwoqqCnp4q/wZHPA9xZ
iU8kMwZNVVqNyR/vBR1Gftuwm1KOjCHzYHe4MpoI1LlY2bHa6j2mzDDrHiQsnAGM
iH6PPWFSAylKt+33TpL5IPfQq2ilVQKDVAe4Pr5b5QTtaWodpSFMI/u3xxdjkciR
i+Ifp85GRU0PdGZvH2e4oyqPryrsSzINUQXtNFi6vHrATcRB8thhDMaGUK/Aq/Bf
oOgqyANg5XBIUc9YzGhPWg==
`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 448)
`pragma protect data_block
WS5Ie3mp9HR9SfWNOfWX+27rAy9yfSqdQzCZ6mG/zxIxsJQwnaOpZWxiU0DC3wMx
zVYSUGWvcuKOTT2FaxK5HQJ/n6rhYOL7bAdk8piLn6DbgjV68fwh2B8gr2MhvExJ
y26Uh3KBcu+3lLF5B6BvXZjLZ7eKIhAOKjYlSqiyCMGm/xcnz2NFELxpDrB8zvHU
Vd8vrdOLWZ2Phhy6hRfegVRpxCXHEPNC4Io403ix/BiL4hFkuZicy+uJPPq8xphP
cmbuaFIWUB059V++E7InCheqscD7m8TGUt18bcf/0zep8pJ2N2fIVtgfOuSg6oGY
rNBGGij7dX0RfACUZ71pMeghuS+1RTLOyL/OSrp55y3+QZhHjR2/eY3EAiX0wJ2c
C8Nk6sJgRW5kDU9Hmyr2/MrYcOjiC2xe/3zbK0Wn/WE/CHNp5WaVNM7XmdM9BCrc
3D8Z6Sd/+pYwJDs5IStFEyu4mzgUeHims8ldERCMBtykTE0hoQqmSPQGtswTCvXU
D6rU/h6bk6sipRr87ZaJV4X/naLRVwF/zQsERPsqHMefCHtIEMf/RqQKiu8e2eB5
3mzAT7YPj1fS4sleKwyTEw==
`pragma protect end_protected
endmodule

//--------------------------------------------------------------------
// Verilog HDL for "DR1_LOGIC_ODDRx2l", "functional"
//--------------------------------------------------------------------
`timescale 1 ns / 1 ps

module DR1_LOGIC_ODDRx2l (
        q,
        sclk,
        d3,
        d2,
        d1,
        d0,
        rst
);
output           q;          //  [Template:Serial data output.]

input            sclk;      //  [Template:Clock input of 1/2 data rate.]
input            d3;        //  [Template:3th bit parallel data.]
input            d2;        //  [Template:2th bit parallel data.]
input            d1;        //  [Template:1th bit parallel data.]
input            d0;        //  [Template:0th bit parallel data.]
input            rst;       //  [Template:Reset,high active.]

parameter ASYNCRST      = "ENABLE";      //  "ENABLE", "DISABLE". [Template:Asynchronous reset.]

`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "Anlogic"
`pragma protect encrypt_agent_info = "Anlogic Encryption Tool anlogic_2019"
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
yg43oppMvgR3Zdhy44+EtAu5Jb7PYVNSo5nc7u1Ua0yizuIJJxabrn99YKEQ8Hw4
ngnDKLgGqjshlD63/Op/IByzZ1MdsHYR9WA6+YBo8xCr103vhP8CpBb/ZNNnuf4j
8oqYMQIbtdfrhTmC4BOdH+l0Io6k9hv7sfjEsn0qusw=
`pragma protect key_keyowner = "Synopsys", key_keyname = "SNPS-VCS-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
NqSI27u5rbHyoiOjg+9c0Y0H7U6vVkfg4NX7KCT9UeKVAVD75LbfljxfxAmrCV2H
EUVP0ra/y97vxpuUtrI3WSdqGokUJ27wCU9oNtucWaS2AMCwHlUw59YCLBcXLVXb
PwEFN16MK9mHofEKXddDwoK7YKivK3cPaPkftDsqMPU=
`pragma protect key_keyowner = "Cadence Design Systems.", key_keyname = "CDS_RSA_KEY_VER_1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
JljM/RBPOdJrHBCnUBp/Mnwetw76+ZJDBc7GWET1FKFDHha8knqrw7g99ZI8H1Tm
zAwhbCBujv3qGWeXXjTcrgEId5RvQe1W5qKkHBNGHkjHoOo64IpZHSB28INDl9to
wt6ULTvdaP0EAZyZim+Aaun2k0hhExvgHRkOsPf8uB7gLyTxzAoy3rEU5zdwO4yo
SkSErE4yoJyCY68fZxa35NQTKiEUF+FWjvAq3r2aHJPo9GBjZh+KWeUQDfIyWx6Y
Rm4qZm0fWBLvE+GmiVf+cB+td2iRYNsUu9sL5Ty42WQV5mzyo1l4iRx8VYhx7YJW
tQLuj3BIIEML63IRzNe6rg==
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 128)
`pragma protect key_block
R/bqlKjC6AosVtQy/59Yoqnt6rKlxF2Ag1K4OPzA3xapjf3TxwJqaKOgUQCvnLMF
qQRqdwKO8ycVKe+Lw4tfcQNfRrfa7CDWhM1YU5mYOiKG5bEG9JFo75rG4io+Z+7d
94Xk9ep1RqBnfR50kc2MLZSSboKBAw+i/BM8k4iueJE=
`pragma protect key_keyowner = "Mentor Graphics Corporation", key_keyname = "MGC-VERIF-SIM-RSA-2"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
Y5MIdHrKDti+5JlWIfGP3oLHd6bcgKxslUyxzsKAN6WiFd2PpLUkmCiNc3c1Cqct
SgKROh9uZrsQUcGrTZKU85C0oDtU2yExgfadwxZh+C2C8ef/dA9tWdh3eWAYmX1b
+GnbuiXC07hKz0Ls11PJwm0459PDjK7PxhloRpuiMzDBrKOMRee5tyh1YNDuSTC+
GFXPI4O4Fn4foBjouBkdhqKjggCuBx8mw/z/gl84zjbSYHZEEDKJpD4oUjskbVng
HjvZbfrELT7Qq+iOF42V5uN+Di7pR65diUXCikncEWIz8Auy3C+hjV9R2CzaTsNt
Xr5lM1r10lYL7KM3Ov7zkA==
`pragma protect key_keyowner = "Univista", key_keyname = "UV-ENC-RSA-1"
`pragma protect key_method = "rsa"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 256)
`pragma protect key_block
DF4Smza0H4Yhou4a7mdVr9z3yvBmA4gseskSUapt+o3p1q7w1jDWme+LG7wmPrnS
xChWurLRiUXTWwz4ZGNPc87eby0AJN28W8DratWw8LyiZS1QXyovIsYLsiSnyDWG
xR45RfL4W386XCGENEHSie8TZBrwLVez71/aINc2YWh51RFQeDda0JopkpnjQ9QC
X30htsS0QEi/+vlH1/lcOnQfT/zlXPgKv02JleZh/+VSEyuuEXS4F9/jBDmXpvNB
xnuKG0iyrxmWeSH3z1ZdOYwoikcyS1tWRs3tpcPipZxt+KUzAxHPWUMR7p3cZLDC
DO4K3bx6BMwoQlHpQjacNg==
`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 64, bytes = 672)
`pragma protect data_block
hfrzJOhGg7sh/OtZeWfRSjsXmwqbETE9FamvkOBDexqs8P0G9RaNiEpMsczebPjw
7vE4gV75K1ZECOTw6QiqbowQr6bqTt9Wp2QtxEaU3UeT3JTr9s99Cgz5r/TsH3wD
ilijKHAL9pb/aIYO/zWLfQQ9VRDA4KNXXaZ0M4MPlFxiVbwTTN+DQNjrH273rwBX
vuxJYz5b2DK3mcbNtUNu44E1quQuYlDdPL7G9SncCdmB/YYjT+37M/qmDV3OsNZj
6ZicnmGcreMLN+PpWeH8MIz6JKOJIE35Y+SiNbzwAAT2e+/4hUFeM05HOWxp9v7a
snxRbt17E4lxVQXcgzry61wdcX+gA4Bf8DBXI8bKFvHhl1lsJB67nnrbOQBXZhLo
ijDlTne/o9/Z+UbLDA7uQ0nv8ex2kqbrf04FmErIeFKirYbkUY6Bk4txpheQpyV9
awT7Mie9pNOld6Iq6QaEq3VbpAZRxlCtESg23b8S5x4oxAZOC8XFAEK/Sql2zN0U
nuERMOr4o80uVqPgUbEKnmRfdHpgVGyQB4FIAwfslzlMLTQrmz/1iYt/BIsQVHFn
6mFzibpfvCRIaKQM5RyobfVSBP7T73luP84EOwaxTbzetflUkNdmc0+pkh+n6pgm
1hVqGw8kJE+RcjPkXioh1TBLyBRkNQVPKQ5nK39XAg2YyIW4DLQI2KvOkGIH9Rs9
QXiyGglmVl8lZ9RJizecQzD3/wN5xZ0RQgVmMF3ajTXdztpmlMvdCEQqhT+u4ncH
pucPYUYAkhpn9BVs4UweqTtWIM5JpOyZ0LIBo8FUT6y/EWKdnyEdIk3+NPj5s/cQ
omy6FL4WA3jLrHYvD8suYh5ai3D4YWp7Rb9mkZsZE1SLFzRi4Pyt0uNITH3sUALn
`pragma protect end_protected

endmodule

