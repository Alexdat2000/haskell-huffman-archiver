# Compression ratios

```
uniform:  100000 B  →  13528 B  (14% of original)
cyclic:  100000 B  →  101028 B  (101% of original)
sparse:  100000 B  →  13528 B  (14% of original)
```

# Benching time
```
benchmarking compress/uniform         
time                 14.29 ms   (12.78 ms .. 15.38 ms)
                     0.950 R²   (0.903 R² .. 0.979 R²)
mean                 14.06 ms   (13.41 ms .. 14.99 ms)
std dev              1.920 ms   (1.397 ms .. 2.789 ms)
variance introduced by outliers: 66% (severely inflated)
                                      
benchmarking compress/cyclic          
time                 197.1 ms   (182.6 ms .. 210.1 ms)
                     0.996 R²   (0.986 R² .. 1.000 R²)
mean                 196.6 ms   (189.6 ms .. 201.8 ms)
std dev              8.148 ms   (4.999 ms .. 13.40 ms)
variance introduced by outliers: 14% (moderately inflated)
                                      
benchmarking compress/sparse          
time                 14.40 ms   (13.68 ms .. 15.03 ms)
                     0.982 R²   (0.960 R² .. 0.994 R²)
mean                 14.01 ms   (13.47 ms .. 14.53 ms)
std dev              1.340 ms   (937.0 μs .. 2.078 ms)
variance introduced by outliers: 46% (moderately inflated)
                                      
benchmarking decompress/uniform       
time                 13.86 ms   (13.22 ms .. 14.58 ms)
                     0.981 R²   (0.960 R² .. 0.995 R²)
mean                 14.65 ms   (14.19 ms .. 15.21 ms)
std dev              1.248 ms   (999.7 μs .. 1.597 ms)
variance introduced by outliers: 42% (moderately inflated)
                                      
benchmarking decompress/cyclic        
time                 78.83 ms   (65.92 ms .. 86.90 ms)
                     0.972 R²   (0.930 R² .. 0.999 R²)
mean                 74.98 ms   (71.99 ms .. 77.55 ms)
std dev              4.925 ms   (3.078 ms .. 8.197 ms)
variance introduced by outliers: 17% (moderately inflated)
                                      
benchmarking decompress/sparse        
time                 23.80 ms   (21.86 ms .. 26.01 ms)
                     0.977 R²   (0.959 R² .. 0.991 R²)
mean                 24.91 ms   (23.69 ms .. 27.99 ms)
std dev              4.180 ms   (1.653 ms .. 7.536 ms)
variance introduced by outliers: 67% (severely inflated)
```