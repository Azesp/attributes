namespace Azesp.Attributes;

[System.AttributeUsage(System.AttributeTargets.Property, AllowMultiple = true, Inherited = false)]
public sealed class BindingAliasAttribute : System.Attribute
{
    public BindingAliasAttribute(string name) => Name = name;
    public string Name { get; }
}

[System.AttributeUsage(System.AttributeTargets.Property, AllowMultiple = false, Inherited = false)]
public sealed class SensitiveAttribute : System.Attribute { }
