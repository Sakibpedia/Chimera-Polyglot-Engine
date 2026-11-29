(let [line (read-line)
      i (.indexOf line " ")
      op (if (< i 0) line (.substring line 0 i))
      arg (if (< i 0) "" (.substring line (inc i)))
      rot13 (fn [s] (apply str (map (fn [c]
               (cond (and (>= (int c) 65) (<= (int c) 90)) (char (+ 65 (mod (+ (- (int c) 65) 13) 26)))
                     (and (>= (int c) 97) (<= (int c) 122)) (char (+ 97 (mod (+ (- (int c) 97) 13) 26)))
                     :else c)) s)))
      prime (fn [n] (cond (< n 2) false (< n 4) true (even? n) false
                          :else (not-any? #(zero? (mod n %)) (range 3 (inc (Math/sqrt n)) 2))))
      fib (fn [n] (loop [k n a 0N b 1N] (if (zero? k) a (recur (dec k) b (+ a b)))))
      nums (map #(Integer/parseInt (clojure.string/trim %)) (clojure.string/split arg #","))
      r (case op
          "echo" arg
          "upper" (.toUpperCase arg)
          "lower" (.toLowerCase arg)
          "reverse" (apply str (reverse arg))
          "palindrome" (if (= arg (apply str (reverse arg))) "true" "false")
          "rot13" (rot13 arg)
          "words" (str (count (re-seq #"\S+" arg)))
          "fib" (str (fib (Integer/parseInt arg)))
          "prime" (if (prime (Integer/parseInt arg)) "true" "false")
          "fact" (str (reduce * 1N (range 2N (inc (bigint (Integer/parseInt arg))))))
          "sum" (str (reduce + 0 nums))
          "sort" (clojure.string/join "," (sort nums))
          "b64" (String. (java.util.Base64/getEncoder) (encodeToString (.getBytes arg "UTF-8")))
          "sha256" (apply str (map #(format "%02x" %) (seq (.digest (java.security.MessageDigest/getInstance "SHA-256") (.getBytes arg "UTF-8")))))
          "ERROR: unknown op")]
  (println r))
