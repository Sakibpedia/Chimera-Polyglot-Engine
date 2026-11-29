program chimera
  implicit none
  character(len=16384) :: line, argbuf, result, tmp
  character(len=32) :: num
  integer :: p, n, i, k, cnt
  integer(kind=8) :: a, b, t, x, fibn, prime_n
  integer(kind=8), allocatable :: vals(:)
  logical :: ok

  read(*,'(A)') line
  p = index(line, ' ')
  if (p == 0) then
     argbuf = ''
  else
     result = line(1:p-1)
     line = line(p+1:)
     argbuf = line
  end if
  if (p == 0) result = trim(line)

  select case (trim(result))
  case ('echo')
     result = trim(argbuf)
  case ('upper')
     call case_convert(argbuf, .true.)
     result = trim(argbuf)
  case ('lower')
     call case_convert(argbuf, .false.)
     result = trim(argbuf)
  case ('reverse')
     call reverse_str(argbuf)
     result = trim(argbuf)
  case ('palindrome')
     tmp = argbuf
     call reverse_str(tmp)
     result = merge('true', 'false', trim(tmp) == trim(argbuf))
  case ('rot13')
     do i = 1, len_trim(argbuf)
        k = iachar(argbuf(i:i))
        if (k >= 65 .and. k <= 90) then
           argbuf(i:i) = achar(65 + mod(k - 65 + 13, 26))
        else if (k >= 97 .and. k <= 122) then
           argbuf(i:i) = achar(97 + mod(k - 97 + 13, 26))
        end if
     end do
     result = trim(argbuf)
  case ('words')
     cnt = 0
     do i = 1, len_trim(argbuf)
        if (argbuf(i:i) /= ' ' .and. argbuf(i:i) /= char(9)) then
           if (i == 1) cnt = cnt + 1
           if (argbuf(i-1:i-1) == ' ' .or. argbuf(i-1:i-1) == char(9)) cnt = cnt + 1
        end if
     end do
     write(num, '(I0)') cnt
     result = trim(num)
  case ('fib')
     read(argbuf, *) n
     a = 0; b = 1
     do i = 1, n
        t = a; a = b; b = t + b
     end do
     write(num, '(I0)') a
     result = trim(num)
  case ('prime')
     read(argbuf, *) prime_n
     result = 'false'
     if (prime_n >= 2) then
        if (prime_n < 4) then
           result = 'true'
        else if (mod(prime_n, 2) /= 0) then
           ok = .true.
           do i = 3, int(sqrt(real(prime_n))) + 1, 2
              if (mod(prime_n, int(i,8)) == 0) ok = .false.
           end do
           result = merge('true', 'false', ok)
        end if
     end if
  case ('fact')
     read(argbuf, *) n
     x = 1
     do i = 2, n
        x = x * int(i,8)
     end do
     write(num, '(I0)') x
     result = trim(num)
  case ('sum')
     call parse_ints(argbuf, vals, cnt)
     x = 0
     do i = 1, cnt
        x = x + vals(i)
     end do
     write(num, '(I0)') x
     result = trim(num)
  case ('sort')
     call parse_ints(argbuf, vals, cnt)
     call sort_ints(vals, cnt)
     result = ''
     do i = 1, cnt
        write(num, '(I0)') vals(i)
        if (i > 1) result = trim(result) // ','
        result = trim(result) // trim(num)
     end do
  case default
     result = 'ERROR: unknown op'
  end select
  write(*,'(A)') trim(result)
contains
  subroutine reverse_str(s)
    character(len=*), intent(inout) :: s
    character(len=len(s)) :: t
    integer :: j, m
    m = len_trim(s)
    do j = 1, m
       t(j:j) = s(m-j+1:m-j+1)
    end do
    s = t
  end subroutine
  subroutine case_convert(s, toup)
    character(len=*), intent(inout) :: s
    logical, intent(in) :: toup
    integer :: j, c
    do j = 1, len_trim(s)
       c = iachar(s(j:j))
       if (toup) then
          if (c >= 97 .and. c <= 122) s(j:j) = achar(c - 32)
       else
          if (c >= 65 .and. c <= 90) s(j:j) = achar(c + 32)
       end if
    end do
  end subroutine
  subroutine parse_ints(s, v, c)
    character(len=*), intent(in) :: s
    integer(kind=8), allocatable, intent(out) :: v(:)
    integer, intent(out) :: c
    integer :: pos, start
    allocate(v(1024))
    c = 0; start = 1
    do pos = 1, len_trim(s) + 1
       if (pos > len_trim(s) .or. s(pos:pos) == ',') then
          if (pos > start) then
             c = c + 1
             read(s(start:pos-1), *) v(c)
          end if
          start = pos + 1
       end if
    end do
  end subroutine
  subroutine sort_ints(v, c)
    integer(kind=8), intent(inout) :: v(:)
    integer, intent(in) :: c
    integer :: i2, j2
    integer(kind=8) :: key
    do i2 = 2, c
       key = v(i2); j2 = i2 - 1
       do while (j2 >= 1 .and. v(j2) > key)
          v(j2+1) = v(j2); j2 = j2 - 1
       end do
       v(j2+1) = key
    end do
  end subroutine
end program
