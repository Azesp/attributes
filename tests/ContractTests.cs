using System.Reflection;
using Azesp.Attributes;
using Xunit;

[Trait("Category", "Contract")]
public class ContractTests
{
    private class Model
    {
        [BindingAlias("first"), BindingAlias("second"), Sensitive]
        public virtual string? Value { get; set; }
    }

    private sealed class Derived : Model
    {
        public override string? Value { get; set; }
    }

    [Fact, Trait("Description", "Property aliases retain both values and the sensitivity marker.")]
    public void MetadataRoundTrip()
    {
        var field = typeof(Model).GetProperty(nameof(Model.Value))!;
        Assert.Equal(new[] { "first", "second" }, field.GetCustomAttributes<BindingAliasAttribute>()
            .Select(a => a.Name).Order());
        Assert.NotNull(field.GetCustomAttribute<SensitiveAttribute>());
    }

    [Fact, Trait("Description", "Overridden properties do not inherit sensitive metadata or aliases.")]
    public void NoImplicitInheritance()
    {
        var field = typeof(Derived).GetProperty(nameof(Derived.Value))!;
        Assert.False(Attribute.IsDefined(field, typeof(BindingAliasAttribute), true));
        Assert.False(Attribute.IsDefined(field, typeof(SensitiveAttribute), true));
    }
}
