using System;
using System.Collections.Generic;
using BankMode;

// 관리자 단계의 실패가 결과에 반영되는지 확인한다. 서비스·프로세스는 건드리지 않는다
internal static class OperationResultTests
{
    private static int passed;

    private static void Check(string name, bool condition)
    {
        if (!condition) throw new Exception("실패: " + name);
        passed++;
        Console.WriteLine("통과: " + name);
    }

    private static int Main()
    {
        try
        {
            var log = new List<string>();
            var c = new Ctx { Log = log.Add };
            c.MergeElevated(new[] { "  ! A: 중지를 허용하지 않는 서비스 (자체 보호)", "  - B 중지", "  ! C.exe 종료 실패" }, 1);
            Check("관리자 로그의 실패 줄만 센다", c.Failures == 2);
            Check("관리자 로그를 빠짐없이 한 번씩 전달한다", log.Count == 3);

            log.Clear();
            c = new Ctx { Log = log.Add };
            c.MergeElevated(new[] { "  - B 중지" }, 0);
            Check("모두 성공하면 실패가 0이다", c.Failures == 0 && log.Count == 1);

            c = new Ctx { Log = log.Add };
            c.MergeElevated(new string[0], -1);
            Check("로그 없이 비정상 종료해도 실패로 센다", c.Failures == 1);

            c = new Ctx { Log = log.Add, Failures = 1 };
            c.MergeElevated(new string[0], 1);
            Check("앞 단계 실패가 있어도 비정상 종료를 따로 센다", c.Failures == 2);

            Check("실패도 남은 것도 없을 때만 성공이다",
                Bank.OffSucceeded(0, 0) && !Bank.OffSucceeded(1, 0) && !Bank.OffSucceeded(0, 1));
            Check("성공하면 '끄기 완료'로 안내한다", Bank.OffMessage(0, 0, 0) == "끄기 완료");
            Check("실패하면 '완료'라고 하지 않는다", !Bank.OffMessage(1, 0, 0).Contains("완료"));
            Check("남은 개수를 안내하고 '완료'라고 하지 않는다",
                Bank.OffMessage(0, 2, 0).Contains("2개는 아직 실행 중") && !Bank.OffMessage(0, 2, 0).Contains("완료"));

            Console.WriteLine("작업 결과 검사 {0}개 통과", passed);
            return 0;
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine(ex.ToString());
            return 1;
        }
    }
}
