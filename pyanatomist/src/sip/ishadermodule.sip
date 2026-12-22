namespace anatomist
{

  struct ShaderParameter
  {
%TypeHeaderCode
#include <anatomist/surface/IShaderModule.h>
%End

    enum Type
    {
      Float,
      Int,
      Bool,
      Vec2,
      Vec3,
      Vec4,
      Color   ///< RGBA, components in [0, 1] (vec4 in GLSL)
    };

    std::string name;
    Type type;
    vector_FLOAT defaultValue;
    float minimum;
    float maximum;
    std::string label;

    static unsigned components( Type t );
%Docstring
    Number of components of a type.
%End

    static const char * glslType( Type t );

    static std::string uniformName( const std::string & module,
                                    const std::string & parameter );
%Docstring
    Uniform name of a parameter of a module:
    "u_" + module name + "_" + parameter name, every character that is
    not a letter or a digit being replaced by '_'.
%End
  };


  class IShaderModule : public carto::RCObject
  {
%TypeHeaderCode
#include <anatomist/surface/IShaderModule.h>
%End

    public:
      virtual ~IShaderModule();

      virtual std::string name() const = 0;
%Docstring
      Unique name of the module, "<owner>.<module>",
      e.g. "anatomist.blinnPhong" or "monplugin.contour".

      Used to request the module from ShaderModuleRegistry, and as part of
      the program cache key.
%End

      virtual ShaderKind kind() const = 0;
%Docstring
      Illumination model or effect.
%End

      virtual EffectPhase phase() const;
%Docstring
      Place of the effect among the other effects (effects only).

      Effects are applied in phase order, then by name.
      EffectPhase.Output is reserved to Anatomist.
%End

      virtual bool windowOnly() const;
%Docstring
      True for an effect meant for a whole window only (fog,
      depth peeling): added with GLWidgetManager.addWindowShaderModule(),
      and not offered per object in the Shader tab.

      Default: true for Output effects, false otherwise.
%End

      virtual vector_STRING objectTypes() const;
%Docstring
      Object types the module is restricted to.

      Names as returned by AObject.objectTypeName(obj.type()):
      historical names for the base types ("VOLUME", "SURFACE",
      "TEXTURED SURF."...), the registered name for the others
      ("VObject", "ClippedObject", plugin types...).

      Empty (default): no restriction. Whatever this returns, Anatomist
      also checks that the module fits the shader templates of the object
      (placeholders present, program compiles): see
      ShaderModuleRegistry.isCompatible(). Declare a restriction only for
      what those checks cannot see, e.g. a module that compiles everywhere
      but only makes sense on meshes.
%End

      virtual vector_STRING excludedObjectTypes() const;
%Docstring
      Object types the module must not be used on (same names as
      objectTypes()).

      The opposite of objectTypes(): every object except these. Both can
      be given; an object must then be listed by objectTypes() and not by
      this one. Default: none.
%End

      virtual vector_ShaderParameter parameters() const;
%Docstring
      User-adjustable values of the module (see ShaderParameter).

      Their uniforms are declared and set by Anatomist. Default: none.
%End

      bool isIlluminationModel() const;
%Docstring
      Shortcut for kind() == ShaderKind.Illumination.
%End

      virtual std::string snippet( anatomist::ShaderStage stage, anatomist::ShaderSlot slot ) const;
%Docstring
      GLSL code to insert in a shader stage, at a given slot.

      The code replaces the {Illumination Model <Slot>} placeholder of
      the stage template for an illumination model, or is appended to the
      {Effect <Slot>} placeholder for an effect. An empty string inserts
      nothing.

      The default implementation returns, for the fragment stage only:
      - Uniforms: getUniformDeclarations(),
      - Functions: getFunctionImplementation(),
      - Call: getFunctionCall(),
      and nothing for Begin and for the other stages. Override it to add
      code to the vertex or geometry shader, or to use the Begin slot.
%End

      virtual std::string getUniformDeclarations() const;
%Docstring
      Returns GLSL uniform declarations required by this module
      (fragment shader). Used by the default snippet().

      The returned string is expected to be a *raw string literal*,
      so it can contain multi-line GLSL code directly.
      Example::

        return """
        uniform float u_myModule_strength;
        uniform vec3 u_myModule_color;
        """

      Do not redeclare the uniforms already declared by the template
      (main.fs.glsl), such as the material ones (u_materialAmbient,
      u_materialDiffuse...): GLSL refuses a second declaration.

      See the implementation of \c BlinnPhongIlluminationModel for reference.
%End

      virtual std::string getFunctionImplementation() const;
%Docstring
      Returns the GLSL function implementation for this module
      (fragment shader). Used by the default snippet().

      See blinnPhongIlluminationModel.cc for a concrete implementation.
%End

      virtual std::string getFunctionCall() const;
%Docstring
      Returns the GLSL code that applies this module to the current color
      (fragment shader). Used by the default snippet().

      The snippet is inserted in the fragment shader \c main(), and is
      expected to *combine its result with the variable* \c color, which
      carries the current fragment color.

      Example::

        return """
        vec4 myModuleResult = myModuleFunction(...);
        color = mix(color, myModuleResult, 0.5);
        """
%End

      virtual void setupObjectUniforms( QOpenGLShaderProgram & program,
                                        anatomist::GLComponent & obj ) const = 0;
%Docstring
      Sets per-object uniforms before drawing.
      This method is typically used to set uniforms such as material properties.
      Automatically called for each rendered object by \c GLObjectUniforms.callList().
%End

      virtual void setupSceneUniforms( QOpenGLShaderProgram & program,
                                       anatomist::GLWidgetManager & scene ) const = 0;
%Docstring
      Sets scene-level uniforms shared by all objects using the same program.

      This method is typically used to set lighting or camera-related parameters
      (for example the viewer position or light direction).
      Called once per program group, before its first rendered object, by \c GLSceneUniforms.callList().
%End
  };

};
