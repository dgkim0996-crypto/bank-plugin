using System;
using System.Collections.Generic;
using BankMode;

internal static class ClassifierTests
{
    private static int passed;

    private static void Check(string name, bool condition)
    {
        if (!condition) throw new Exception("실패: " + name);
        passed++;
        Console.WriteLine("통과: " + name);
    }

    private static VendorRule Rule(string name, params string[] matches)
    {
        return new VendorRule { Name = name, Match = new List<string>(matches) };
    }

    private static Settings SettingsWith(params VendorRule[] rules)
    {
        return new Settings { Vendors = new List<VendorRule>(rules) };
    }

    private static int Main()
    {
        try
        {
            VendorRule product = Rule("Product", @"Product\Agent");
            Classifier classifier = new Classifier(SettingsWith(product));

            Check("대소문자와 슬래시를 정규화한다",
                object.ReferenceEquals(product, classifier.Find(@"C:/Program Files/PRODUCT/agent/agent.exe")));
            Check("경로 조각 뒤에 하위 폴더가 와도 일치한다",
                object.ReferenceEquals(product, classifier.Find(@"D:\Apps\Product\Agent\bin\worker.exe")));
            Check("같은 접두어만 가진 다른 폴더는 일치하지 않는다",
                classifier.Find(@"C:\Apps\Product\AgentProxy\worker.exe") == null);
            Check("파일 확장자 앞에서 끝나는 경로 조각은 일치한다",
                object.ReferenceEquals(product, classifier.Find(@"C:\Apps\Product\Agent.exe")));

            Settings unsafeSettings = SettingsWith(Rule("Unsafe", "system32", @"..\Vendor", @"Vendor\*"));
            Classifier safeClassifier = new Classifier(unsafeSettings);
            Check("위험한 분류 규칙 세 개를 거부한다", Classifier.InvalidMatchCount(unsafeSettings) == 3);
            Check("거부한 시스템 폴더 규칙으로 분류하지 않는다",
                safeClassifier.Find(@"C:\Windows\System32\example.exe") == null);

            Console.WriteLine("분류기 검사 {0}개 통과", passed);
            return 0;
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine(ex.ToString());
            return 1;
        }
    }
}
