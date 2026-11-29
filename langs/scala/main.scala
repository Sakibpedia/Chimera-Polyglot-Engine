import scala.io.StdIn
import java.security.MessageDigest
import java.util.Base64

val line = StdIn.readLine()
if (line != null) {
  val i = line.indexOf(' ')
  val op = if (i < 0) line else line.substring(0, i)
  val arg = if (i < 0) "" else line.substring(i + 1)
  def rot13(s: String): String = s.map {
    case c if c >= 'A' && c <= 'Z' => ('A' + (c - 'A' + 13) % 26).toChar
    case c if c >= 'a' && c <= 'z' => ('a' + (c - 'a' + 13) % 26).toChar
    case c => c
  }
  def prime(n: Long): Boolean = {
    if (n < 2) false else if (n < 4) true else if (n % 2 == 0) false
    else { var i = 3L; var ok = true; while (i * i <= n) { if (n % i == 0) ok = false; i += 2 }; ok }
  }
  val r = op match {
    case "echo" => arg
    case "upper" => arg.toUpperCase
    case "lower" => arg.toLowerCase
    case "reverse" => arg.reverse
    case "palindrome" => if (arg == arg.reverse) "true" else "false"
    case "rot13" => rot13(arg)
    case "words" => arg.trim.split("\\s+").filter(_.nonEmpty).length.toString
    case "fib" => { val n = arg.toIntOption.getOrElse(0); var a = BigInt(0); var b = BigInt(1); for (_ <- 0 until n) { val t = a; a = b; b = t + b }; a.toString }
    case "prime" => if (prime(arg.toLongOption.getOrElse(0L))) "true" else "false"
    case "fact" => (BigInt(1) /: (2 to arg.toIntOption.getOrElse(0)))(_ * _).toString
    case "sum" => arg.split(",").map(_.trim.toLongOption.getOrElse(0L)).sum.toString
    case "sort" => arg.split(",").map(_.trim.toIntOption.getOrElse(0)).sorted.mkString(",")
    case "b64" => Base64.getEncoder.encodeString(arg.getBytes("UTF-8"))
    case "sha256" => MessageDigest.getInstance("SHA-256").digest(arg.getBytes("UTF-8")).map("%02x".format(_)).mkString
    case _ => "ERROR: unknown op"
  }
  println(r)
}
