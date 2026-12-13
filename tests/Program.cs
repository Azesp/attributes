using Azesp.Attributes;
using System.Reflection;

class Model {
    [BindingAlias("first"), BindingAlias("second"), Sensitive]
    public virtual string? Value { get; set; }
}
sealed class Derived : Model {
    public override string? Value { get; set; }
}
static class Program {
    static void Check(bool valid) {
        if (!valid) throw new Exception("Metadata mismatch");
    }
    static void Main() {
        var p = typeof(Model).GetProperty("Value")!;
        var aliases = p.GetCustomAttributes<BindingAliasAttribute>().Select(x => x.Name).Order().ToArray();
        Check(aliases.SequenceEqual(new[]{"first","second"}) && p.IsDefined(typeof(SensitiveAttribute), false));
        var derived = typeof(Derived).GetProperty("Value")!;
        Check(!Attribute.IsDefined(derived, typeof(SensitiveAttribute), true));
        Check(!Attribute.IsDefined(derived, typeof(BindingAliasAttribute), true));
        var alias = typeof(BindingAliasAttribute);
        var sensitive = typeof(SensitiveAttribute);
        Check(alias.Assembly == sensitive.Assembly && alias.Assembly.GetExportedTypes().Length == 2);
        foreach (var t in new[]{alias, sensitive}) {
            var u = t.GetCustomAttribute<AttributeUsageAttribute>()!;
            Check(t.IsSealed && t.BaseType == typeof(Attribute));
            Check(u.ValidOn == AttributeTargets.Property && !u.Inherited && u.AllowMultiple == (t == alias));
            var members = t.GetMembers(BindingFlags.Public | BindingFlags.Instance |
                BindingFlags.Static | BindingFlags.DeclaredOnly).Select(x => x.Name).Order().ToArray();
            Check(members.SequenceEqual(t == alias ? new[]{".ctor","get_Name","Name"}.Order() : new[]{".ctor"}));
        }
        Check(alias.GetConstructor(new[]{typeof(string)}) != null);
        Check(sensitive.GetConstructor(Type.EmptyTypes) != null);
        Check(alias.GetProperty("Name") is { CanWrite: false } property && property.PropertyType == typeof(string));
    }
}
