using Azesp.Attributes;
using System.Reflection;
[System.AttributeUsage(System.AttributeTargets.Class)] sealed class Unused : System.Attribute {}
class Model { [BindingAlias("first"), BindingAlias("second"), Sensitive] public string? Value { get; set; } }
static class Program {
 static void Main() {
 var p=typeof(Model).GetProperty("Value")!;
 var aliases=p.GetCustomAttributes<BindingAliasAttribute>().Select(x=>x.Name).OrderBy(x=>x).ToArray();
 if (!aliases.SequenceEqual(new[]{"first","second"}) || !p.IsDefined(typeof(SensitiveAttribute),false)) throw new Exception("Metadata mismatch");
 foreach(var t in new[]{typeof(BindingAliasAttribute),typeof(SensitiveAttribute)}) {
 var u=t.GetCustomAttribute<AttributeUsageAttribute>()!;
 if(u.ValidOn!=AttributeTargets.Property || u.Inherited || u.AllowMultiple!=(t==typeof(BindingAliasAttribute))) throw new Exception("Usage mismatch");
 }
 if(typeof(BindingAliasAttribute).Assembly.GetExportedTypes().Length!=2) throw new Exception("Unexpected public API");
 }
}
