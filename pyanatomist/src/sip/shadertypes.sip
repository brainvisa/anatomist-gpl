
namespace anatomist
{
  namespace shadermodules
  {
%TypeHeaderCode
#include <anatomist/surface/shaderTypes.h>
%End

    const std::string BlinnPhong;
    const std::string DepthPeeling;
    const std::string Fog;
  };

  namespace shaderattributes
  {
    const unsigned Unlit;
    const std::string UnlitName;
  };

  namespace textureunits
  {
    const int FirstPlugin;
    const int LastPlugin;
    const int DepthPeeling;

    int allocate();
%Docstring
    Gives a free texture unit in [FirstPlugin, LastPlugin] for the
    object being drawn, or -1 if none is left (a warning is printed).

    To call from IShaderModule.setupObjectUniforms() or
    GLComponent.updateObjectUniforms(), then bind the texture on that
    unit and send the unit to the sampler::

        unit = anatomist.textureunits.allocate()
        if unit >= 0:
            GL.glActiveTexture(GL.GL_TEXTURE0 + unit)
            GL.glBindTexture(GL.GL_TEXTURE_3D, myTexture)
            GL.glActiveTexture(GL.GL_TEXTURE0)
            program.setUniformValue("u_myplugin_data", unit)

    Two modules (or a module and the object) active on the same object get
    different units. The allocation is reset by Anatomist before each
    object: a unit is valid for the current object only, so allocate it at
    each draw, never keep it.
%End

    void resetAllocation();
%Docstring
    Frees every plugin unit. Called by Anatomist before each object
    (GLObjectUniforms); plugins do not need to call it.
%End
  };

  enum class ShaderKind
  {
    Illumination, ///< lighting model; at most one per program
    Effect        ///< cumulative; effects run in EffectPhase order
  };

  enum class ShaderStage
  {
    Vertex,
    Geometry,
    Fragment
  };

  enum class ShaderSlot
  {
    Uniforms,
    Functions,
    Begin,
    Call
  };

  enum class EffectPhase
  {
    Discard    = 100, ///< removes fragments (clipping, masks)
    Color      = 200, ///< changes the color (contour, toon...)
    Atmosphere = 300, ///< depends on depth or scene (fog...)
    Output     = 900  ///< reserved: must run last (depth peeling)
  };

  enum class RenderPipeline
  {
    Surface, ///< Rasterized geometry (meshes, lines, points...)
    Volume   ///< Volume raymarching (VObject)
  };
};

