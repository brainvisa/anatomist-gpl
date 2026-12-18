#ifndef PYANATOMIST_ISHADERMODULE_H
#define PYANATOMIST_ISHADERMODULE_H

#include <anatomist/surface/IShaderModule.h>
#include <cartobase/smart/rcptr.h>

typedef carto::rc_ptr<anatomist::IShaderModule> rc_ptr_IShaderModule;
typedef std::vector<anatomist::ShaderParameter> vector_ShaderParameter;


inline PyObject* pyanatomistConvertFrom_anatomist_ShaderParameter( void * a )
{
  return sipConvertFromType( a, sipType_anatomist_ShaderParameter, 0 );
}


inline void* pyanatomistConvertTo_anatomist_ShaderParameter( PyObject * o )
{
  int isErr = 0;
  return sipConvertToType( o, sipType_anatomist_ShaderParameter, 0, 0, 0,
                           &isErr );
}


inline int pyanatomistShaderParameter_Check( PyObject* o )
{
  return sipCanConvertToType( o, sipType_anatomist_ShaderParameter,
                              SIP_NOT_NONE | SIP_NO_CONVERTORS );
}

// --

inline PyObject* pyanatomistConvertFrom_anatomist_IShaderModule( void * a )
{
  return sipConvertFromType( a, sipType_anatomist_IShaderModule, 0 );
}


inline void* pyanatomistConvertTo_anatomist_IShaderModule( PyObject * o )
{
  int isErr = 0;
  return sipConvertToType( o, sipType_anatomist_IShaderModule, 0, 0, 0,
                           &isErr );
}


inline int pyanatomistIShaderModule_Check( PyObject* o )
{
  return sipCanConvertToType( o, sipType_anatomist_IShaderModule,
                              SIP_NOT_NONE | SIP_NO_CONVERTORS );
}

#endif
