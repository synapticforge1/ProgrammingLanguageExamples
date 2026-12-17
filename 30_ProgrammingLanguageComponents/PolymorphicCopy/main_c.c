// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC class table (clone chain from the root class, speak, delete) is kept; its Dog and Ferret classes
// became T, S1 and S2 of the shared program, each holding a myValue string.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct object *BaseObj;
typedef struct sclass *Class;
typedef void (*CloneFctn)(BaseObj s, BaseObj clo);
typedef const char * (*SpeakFctn)(BaseObj s);
typedef void (*DestroyFctn)(BaseObj s);

typedef struct sclass {
    size_t csize;		/* size of the class instance */
    const char  *cname;		/* name of the class */
    Class  parent;		/* parent class */

    CloneFctn clone;		/* clone function */
    SpeakFctn speak;		/* speak function */
    DestroyFctn del;		/* delete the object */
} sClass;

typedef struct object {
    Class class;
} SObject;

static 
BaseObj obj_copy( BaseObj s, Class c )
{
    BaseObj clo;
    if (c->parent) 
        clo = obj_copy( s, c->parent);
    else 
        clo = malloc( s->class->csize );

    if (clo)
        c->clone( s, clo );
    return clo;
}

static
void obj_del( BaseObj s, Class c )
{
    if (c->del)
        c->del(s);
    if (c->parent)
        obj_del( s, c->parent);
    else
        free(s);
}

BaseObj ObjClone( BaseObj s )
{ return obj_copy( s, s->class ); }

const char * ObjSpeak( BaseObj s )
{ 
    return s->class->speak(s); 
}

void ObjDestroy( BaseObj s )
{ if (s) obj_del( s, s->class ); }

/* * * * * * */
static
void baseClone( BaseObj s, BaseObj clone)
{  
    clone->class = s->class;
}

static
const char *baseSpeak(BaseObj s)
{
    return "Hello, I'm base object";
}

sClass boc = { sizeof(SObject), "BaseObj", NULL, 
    &baseClone, &baseSpeak, NULL };
Class BaseObjClass = &boc;

/* * * * * * */
/* T - the known type, derived from the base object */

typedef struct sTPart {
    char myValue[32];
} TPart;

typedef struct sT *TObj;

struct sT {
    Class   class;		// parent structure
    TPart   t;
};

static
void tClone( BaseObj s, BaseObj c)
{  
    TObj src = (TObj)s;
    TObj clone = (TObj)c;
    clone->t = src->t;	/* no pointers so strncpys not needed */
}

static
const char *tSpeak( BaseObj s)
{
    TObj d = (TObj)s;
    static char  response[90];
    sprintf(response, "%s Hello %s", d->class->cname, d->t.myValue);
    return response;
}

sClass tc = { sizeof(struct sT), "T", &boc,
    &tClone, &tSpeak, NULL };
Class TClass = &tc;

/* * * * * * * * * */
/* S1 and S2 - derived classes; they add no data, only their own speak */

static
void noClone( BaseObj s, BaseObj c)
{
}

static
const char *s1Speak( BaseObj s)
{
    TObj d = (TObj)s;
    static char  response[90];
    sprintf(response, "%s Meow %s", d->class->cname, d->t.myValue);
    return response;
}

static
const char *s2Speak( BaseObj s)
{
    TObj d = (TObj)s;
    static char  response[90];
    sprintf(response, "%s Woof %s", d->class->cname, d->t.myValue);
    return response;
}

sClass s1c = { sizeof(struct sT), "S1", &tc, &noClone, &s1Speak, NULL };
Class S1Class = &s1c;
sClass s2c = { sizeof(struct sT), "S2", &tc, &noClone, &s2Speak, NULL };
Class S2Class = &s2c;

BaseObj NewObj( Class cls )
{
    TObj o = malloc(cls->csize);
    if (o) {
        o->class = cls;
        strncpy(o->t.myValue, "I'm a T.", 31);
    }
    return (BaseObj)o;
}

static void setValue( BaseObj o, const char *v )
{
    strncpy(((TObj)o)->t.myValue, v, 31);
}

static void speak( BaseObj o )
{
    printf("%s\n", ObjSpeak(o));
}

int main()
{
    printf("creating initial objects of types S1, S2, and T\n");
    BaseObj a = NewObj(S1Class);
    setValue(a, "Green");
    speak(a);

    BaseObj b = NewObj(S2Class);
    setValue(b, "Blue");
    speak(b);

    BaseObj u = NewObj(TClass);
    setValue(u, "Purple");
    speak(u);

    printf("Making copy of a as u, colors and types should match\n");
    ObjDestroy(u);
    u = ObjClone(a);
    speak(u);
    speak(a);
    printf("Assigning new color to u, A's color should be unchanged.\n");
    setValue(u, "Orange");
    speak(u);
    speak(a);

    printf("Assigning u to reference same object as b, colors and types should match\n");
    ObjDestroy(u);
    u = b;
    speak(u);
    speak(b);
    printf("Assigning new color to u. Since u,b references same object b's color changes as well\n");
    setValue(u, "Yellow");
    speak(u);
    speak(b);

    ObjDestroy(a);
    ObjDestroy(b);
    return 0;
}
