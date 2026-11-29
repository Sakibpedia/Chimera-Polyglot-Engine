import java.math.BigInteger
import java.security.MessageDigest
import java.util.Base64

val line = readLine()
if (line != null) {
    val i = line.indexOf(' ')
    val op = if (i < 0) line else line.substring(0, i)
    val arg = if (i < 0) "" else line.substring(i + 1)
    fun rot13(s: String) = s.map { c ->
        when (c) {
            in 'A'..'Z' -> ('A'.code + (c.code - 'A'.code + 13) % 26).toChar()
            in 'a'..'z' -> ('a'.code + (c.code - 'a'.code + 13) % 26).toChar()
            else -> c
        }
    }.joinToString("")
    fun prime(n: Long): Boolean {
        if (n < 2) return false
        if (n < 4) return true
        if (n % 2L == 0L) return false
        var i = 3L
        while (i * i <= n) { if (n % i == 0L) return false; i += 2 }
        return true
    }
    val r = when (op) {
        "echo" -> arg
        "upper" -> arg.toUpperCase()
        "lower" -> arg.toLowerCase()
        "reverse" -> arg.reversed()
        "palindrome" -> if (arg == arg.reversed()) "true" else "false"
        "rot13" -> rot13(arg)
        "words" -> arg.trim().split(Regex("\\s+")).filter { it.isNotEmpty() }.size.toString()
        "fib" -> {
            val n = arg.toIntOrNull() ?: 0
            var a = BigInteger.ZERO; var b = BigInteger.ONE
            repeat(n) { val t = a; a = b; b = t.add(b) }
            a.toString()
        }
        "prime" -> if (prime(arg.toLongOrNull() ?: 0)) "true" else "false"
        "fact" -> {
            val n = arg.toIntOrNull() ?: 0
            var x = BigInteger.ONE
            for (k in 2..n) x = x.multiply(BigInteger.valueOf(k.toLong()))
            x.toString()
        }
        "sum" -> arg.split(',').sumOf { it.trim().toLongOrNull() ?: 0 }.toString()
        "sort" -> arg.split(',').map { it.trim().toIntOrNull() ?: 0 }.sorted().joinToString(",")
        "b64" -> Base64.getEncoder().encodeToString(arg.toByteArray(Charsets.UTF_8))
        "sha256" -> MessageDigest.getInstance("SHA-256").digest(arg.toByteArray(Charsets.UTF_8)).joinToString("") { "%02x".format(it) }
        else -> "ERROR: unknown op"
    }
    println(r)
}
